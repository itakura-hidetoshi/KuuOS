import KUOS.Architecture.DependentOriginationEtaV68
import Mathlib.Order.Hom.CompleteLattice

/-! Complete lattice of saturated families and arbitrary changes of topology.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV69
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
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

abbrev SaturatedFamily := {P : WeightedFamily W // saturation W hi P = P}

/-- Transfer the complete lattice along the actual v68 order isomorphism. -/
def fixedLattice : CompleteLattice (SaturatedFamily W hi) :=
  (closedClassification W hi).toGaloisInsertion.liftCompleteLattice

attribute [scoped instance] fixedLattice

variable {ι : Sort w} (F : ι → SaturatedFamily W hi)

/-- Intersection relative to the ambient family of systems admitting a weighted lift. -/
def familyIntersection : WeightedFamily W :=
  ⟨fun R => weightedLift W R ∧ ∀ i, (F i).val.val R, fun _ h => h.1⟩

def familyUnion : WeightedFamily W :=
  ⟨fun R => ∃ i, (F i).val.val R, by
    intro R h
    obtain ⟨i, r⟩ := h
    exact (F i).val.property R r⟩

theorem intersectionFixed :
    saturation W hi (familyIntersection W hi F) = familyIntersection W hi F := by
  apply le_antisymm _ (extensive W hi _)
  intro R r
  refine ⟨(saturation W hi (familyIntersection W hi F)).property R r, ?_⟩
  intro i
  have h : familyIntersection W hi F ≤ (F i).val := fun _ q => q.2 i
  have k := monotoneSaturation W hi h
  rw [(F i).property] at k
  exact k R r

def meetFamily : SaturatedFamily W hi :=
  ⟨familyIntersection W hi F, intersectionFixed W hi F⟩

def joinFamily : SaturatedFamily W hi :=
  ⟨saturation W hi (familyUnion W hi F), idempotentSaturation W hi _⟩

theorem meetFormula : (⨅ i, F i) = meetFamily W hi F := by
  apply le_antisymm
  · intro R r
    exact ⟨(⨅ i, F i).val.property R r, fun i =>
      (show (⨅ j, F j).val ≤ (F i).val from iInf_le F i) R r⟩
  · exact le_iInf (fun i R r => r.2 i)

theorem joinFormula : (⨆ i, F i) = joinFamily W hi F := by
  apply le_antisymm
  · apply iSup_le
    intro i R r
    exact extensive W hi (familyUnion W hi F) R ⟨i, r⟩
  · have h : familyUnion W hi F ≤ (⨆ i, F i).val := by
      intro R r
      obtain ⟨i, t⟩ := r
      exact (show (F i).val ≤ (⨆ j, F j).val from le_iSup F i) R t
    exact (monotoneSaturation W hi h).trans (⨆ i, F i).property.le

theorem meetMembership (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    (⨅ i, F i).val.val R ↔ weightedLift W R ∧ ∀ i, (F i).val.val R := by
  rw [meetFormula]
  rfl

theorem joinMembership (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    (⨆ i, F i).val.val R ↔ rawAdmissible W (reconstruct W (fun S => ∃ i, (F i).val.val S)) R := by
  rw [joinFormula]
  rfl

section Duality
variable {B : Type v} [CompleteLattice B]
  (e : OrderDual B ≃o SaturatedFamily W hi) (D : ι → B)

theorem reverseSup :
    (e (OrderDual.toDual (⨆ i, D i))).val =
      familyIntersection W hi (fun i => e (OrderDual.toDual (D i))) := by
  rw [OrderDual.toDual_iSup, map_iInf, meetFormula]
  rfl

theorem reverseInf :
    (e (OrderDual.toDual (⨅ i, D i))).val =
      saturation W hi (familyUnion W hi (fun i => e (OrderDual.toDual (D i)))) := by
  rw [OrderDual.toDual_iInf, map_iSup, joinFormula]
  rfl

end Duality

variable (J : ι → GrothendieckTopology (LocalizedContext W))
  (K : ι → GrothendieckTopology (LocalizedContext W)ᵒᵖ)

include hi in
theorem admissibleSup (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    rawAdmissible W (⨆ i, J i) R ↔ weightedLift W R ∧ ∀ i, rawAdmissible W (J i) R := by
  exact Iff.of_eq (congrArg (fun P : WeightedFamily W => P.val R)
    (reverseSup W hi (closedClassification W hi) J))

theorem admissibleInf :
    rawAdmissible W (⨅ i, J i) =
      (saturation W hi (familyUnion W hi
        (fun i => closedClassification W hi (OrderDual.toDual (J i))))).val :=
  congrArg Subtype.val (reverseInf W hi (closedClassification W hi) J)

include hi in
theorem admissibleSupNonempty [Nonempty ι]
    (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    rawAdmissible W (⨆ i, J i) R ↔ ∀ i, rawAdmissible W (J i) R := by
  rw [admissibleSup W hi J R]
  exact ⟨And.right, fun h => ⟨(h (Classical.choice (inferInstance : Nonempty ι))).2, h⟩⟩

theorem generatedSup :
    (generatedClassification W hi (OrderDual.toDual (⨆ i, K i))).val =
      familyIntersection W hi (fun i => generatedClassification W hi (OrderDual.toDual (K i))) :=
  reverseSup W hi (generatedClassification W hi) K

theorem generatedInf :
    (generatedClassification W hi (OrderDual.toDual (⨅ i, K i))).val =
      saturation W hi (familyUnion W hi
        (fun i => generatedClassification W hi (OrderDual.toDual (K i)))) :=
  reverseInf W hi (generatedClassification W hi) K

include hi in
theorem emptyIntersection (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    rawAdmissible W ⊥ R ↔ weightedLift W R := by
  have h := admissibleSup W hi (fun _ : Empty => (⊥ : GrothendieckTopology (LocalizedContext W))) R
  simpa using h

def emptyFamily : WeightedFamily W :=
  ⟨fun _ => False, fun _ h => h.elim⟩

theorem emptyJoin :
    rawAdmissible W ⊤ = (saturation W hi (emptyFamily W)).val := by
  let d := fun _ : Empty => (⊤ : GrothendieckTopology (LocalizedContext W))
  have h : familyUnion W hi (fun i => closedClassification W hi (OrderDual.toDual (d i))) =
      emptyFamily W := by
    apply Subtype.ext
    funext R
    apply propext
    constructor
    · rintro ⟨i, _⟩
      exact Empty.elim i
    · intro q
      exact False.elim q
  have k := admissibleInf W hi d
  rw [h] at k
  simpa [d] using k

theorem finestMembership (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    rawAdmissible W ⊤ R ↔ weightedLift W R ∧ ∀ x : C, IsEmpty (R.obj ⟨x⟩) := by
  constructor
  · intro h
    refine ⟨h.2, fun x => (boundaryEmpty W ⊤ R).mp h.1 x ?_⟩
    trivial
  · rintro ⟨hw, h⟩
    exact ⟨(boundaryEmpty W ⊤ R).mpr (fun x _ => h x), hw⟩

end
#print axioms SaturatedFamily
#print axioms fixedLattice
#print axioms familyIntersection
#print axioms familyUnion
#print axioms intersectionFixed
#print axioms meetFamily
#print axioms joinFamily
#print axioms meetFormula
#print axioms joinFormula
#print axioms meetMembership
#print axioms joinMembership
#print axioms reverseSup
#print axioms reverseInf
#print axioms admissibleSup
#print axioms admissibleInf
#print axioms admissibleSupNonempty
#print axioms generatedSup
#print axioms generatedInf
#print axioms emptyIntersection
#print axioms emptyFamily
#print axioms emptyJoin
#print axioms finestMembership
end KUOS.Architecture.DependentOriginationEtaV69
