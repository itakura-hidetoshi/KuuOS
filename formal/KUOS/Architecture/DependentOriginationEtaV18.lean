import KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV17
open KUOS.Architecture.DependentOriginationEtaV16
open KUOS.Architecture.DependentOriginationEtaV15

/-! Detection of arbitrary weighted presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV18
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV13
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
set_option maxHeartbeats 6000000
noncomputable section

universe u w
variable {I L : Type u} [Category.{u} I] [Category.{u} L]
  (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}))
  (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
  (Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})
  (c : P ⟶ legs F Y)

theorem reconstructedComponent (i : LocallyDiscrete L) :
    ((reconstruct F P Y c).app i).toFunctor = pointComparison F Y c i := rfl

variable (Z : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})

def actionComposition {X : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}} (r : X ⟶ Y) :
    Bicategory.precomp Z r ⋙ action F X Z ≅
      action F Y Z ⋙ Bicategory.precomp (legs F Z) ((action F X Y).obj r) := by
  refine NatIso.ofComponents (fun t =>
    (probeRestriction (probes F) (Bicategory.yoneda₀ X) (Bicategory.yoneda₀ Z)).mapIso
      (Bicategory.yoneda.mapComp r t)) ?_
  intro t u m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext p
  exact Bicategory.associator_inv_naturality_right p r m

def comparisonFactor :
    Bicategory.precomp Z (reconstruct F P Y c) ⋙ compareCone F P Z ≅
      internalComparison F Y c Z := by
  let X := vertex F P
  let r := reconstruct F P Y c
  let b := assembledCone F P
  let d := (action F X Y).obj r
  let E := action F Y Z
  let V := legs F Z
  let i := CategoryTheory.Functor.isoWhiskerRight (actionComposition F Y Z r) (Bicategory.precomp V b)
  let j := CategoryTheory.Functor.isoWhiskerLeft E (Bicategory.associatorNatIsoRight b d V).symm
  let k := CategoryTheory.Functor.isoWhiskerLeft E ((Bicategory.precomposing P (legs F Y) V).mapIso
    (recoverCone F P Y c))
  exact i ≪≫ j ≪≫ k

theorem comparisonTest :
    (internalComparison F Y c Z).IsEquivalence ↔
      (Bicategory.precomp Z (reconstruct F P Y c)).IsEquivalence := by
  let D := Bicategory.precomp Z (reconstruct F P Y c)
  let H := compareCone F P Z
  letI : H.IsEquivalence := assembledUniversal F P Z
  have e := CategoryTheory.Functor.isEquivalence_iff_of_iso (comparisonFactor F P Y c Z)
  change (D ⋙ H).IsEquivalence ↔ _ at e
  constructor
  · intro h
    letI : (D ⋙ H).IsEquivalence := e.mpr h
    exact CategoryTheory.Functor.isEquivalence_of_comp_right D H
  · intro h
    letI : D.IsEquivalence := h
    exact e.mp (by infer_instance)

theorem twoTarget_iff :
    ((internalComparison F Y c (vertex F P)).IsEquivalence ∧
      (internalComparison F Y c Y).IsEquivalence) ↔
    ∀ l, (pointComparison F Y c l).IsEquivalence := by
  let r := reconstruct F P Y c
  constructor
  · rintro ⟨hx, hy⟩ l
    rw [← reconstructedComponent F P Y c l]
    exact componentEquivalence (detectAtEnds r
      ((comparisonTest F P Y c (vertex F P)).mp hx)
      ((comparisonTest F P Y c Y).mp hy)) l
  · intro h
    let e := promote r h
    exact ⟨(comparisonTest F P Y c (vertex F P)).mpr
      (densityPre e (vertex F P)).isEquivalence_functor,
      (comparisonTest F P Y c Y).mpr (densityPre e Y).isEquivalence_functor⟩

theorem arbitraryFibreDetection_iff :
    (∀ T : Pseudofunctor (LocallyDiscrete L) Cat.{u,u},
      (internalComparison F Y c T).IsEquivalence) ↔
    ∀ l, (pointComparison F Y c l).IsEquivalence := by
  constructor
  · intro h
    exact (twoTarget_iff F P Y c).mp ⟨h _, h Y⟩
  · intro h T
    exact (comparisonTest F P Y c T).mpr
      (densityPre (promote (reconstruct F P Y c) h) T).isEquivalence_functor

theorem globalTwoTarget_iff :
    (∀ T : Pseudofunctor (LocallyDiscrete L) Cat.{u,u},
      (internalComparison F Y c T).IsEquivalence) ↔
    ((internalComparison F Y c (vertex F P)).IsEquivalence ∧
      (internalComparison F Y c Y).IsEquivalence) :=
  (arbitraryFibreDetection_iff F P Y c).trans (twoTarget_iff F P Y c).symm

section Stacks
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (J : Pseudofunctor (LocallyDiscrete Iᵒᵖ)
    (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A))
  (H : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{u,u})
  (B : DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A)
  (a : P ⟶ legs (J.comp (completion2Forget (W := W) A).toPseudofunctor)
    (higherStackObjectVal (W := W) A B))

theorem internalDetection_iff
    (hx : (vertex (J.comp (completion2Forget (W := W) A).toPseudofunctor) P).IsStack
      A.generatedTopology) :
    InternalUniversal W A J B a ↔
    ∀ l, (pointComparison (J.comp (completion2Forget (W := W) A).toPseudofunctor)
      (higherStackObjectVal (W := W) A B) a l).IsEquivalence := by
  let K := J.comp (completion2Forget (W := W) A).toPseudofunctor
  let U := higherStackObjectVal (W := W) A B
  constructor
  · intro h
    exact (twoTarget_iff K P U a).mp ⟨h (vertex K P) hx, h U B.2⟩
  · intro h T _
    exact (arbitraryFibreDetection_iff K P U a).mpr h T

theorem groupoidDetection_iff
    (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (hn : ∀ x, Nonempty (A.Index x)) :
    InternalUniversal W A J B a ↔
    ∀ l, (pointComparison (J.comp (completion2Forget (W := W) A).toPseudofunctor)
      (higherStackObjectVal (W := W) A B) a l).IsEquivalence :=
  internalDetection_iff P W A J B a (stackVertex P W A J hi hn).2

end Stacks

section Physical
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable {M : Type} [Category.{0} M]
    (Q : Pseudofunctor (LocallyDiscrete M) Cat.{0,0})
    (D : Pseudofunctor (LocallyDiscrete Mᵒᵖ)
      (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas))
    (B : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)
    (a : Q ⟶ legs (D.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor)
      (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B))

theorem physicalDetection_iff :
    InternalUniversal physicalMarks localizedFaceAtlas D B a ↔
    ∀ l, (pointComparison (D.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor)
      (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B) a l).IsEquivalence :=
  groupoidDetection_iff Q physicalMarks localizedFaceAtlas D B a physicalIso physicalNonempty

theorem physicalArbitraryPreserved
    (h : ∀ l, (pointComparison (D.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor)
      (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B) a l).IsEquivalence)
    (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (E : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S E) :
    let H := (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S E k).lift
    (realize (a ≫ imageLegs (D.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor)
      H (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B))).IsEquivalence :=
  physicalDiagram (Q := Q) S E k D B a ((physicalDetection_iff Q D B a).mpr h)

end Physical
end
#print axioms reconstructedComponent
#print axioms actionComposition
#print axioms comparisonFactor
#print axioms comparisonTest
#print axioms twoTarget_iff
#print axioms arbitraryFibreDetection_iff
#print axioms globalTwoTarget_iff
#print axioms internalDetection_iff
#print axioms groupoidDetection_iff
#print axioms physicalDetection_iff
#print axioms physicalArbitraryPreserved
end KUOS.Architecture.DependentOriginationEtaV18
