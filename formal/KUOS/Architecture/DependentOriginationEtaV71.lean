import KUOS.Architecture.DependentOriginationEtaV70
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Atoms, singleton detectors and unique atomic decompositions of saturated families.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV71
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

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (P : SaturatedFamily W hi)
  (c d : CategoryTheory.ConnectedComponents (LocalizedContext W))

def componentAtom : SaturatedFamily W hi := (liveOrder W hi).symm {c}

theorem atomSupport : liveOrder W hi (componentAtom W hi c) = {c} :=
  (liveOrder W hi).apply_symm_apply _

theorem atomBelow : componentAtom W hi c ≤ P ↔ c ∈ liveOrder W hi P := by
  rw [← (liveOrder W hi).le_iff_le, atomSupport]
  exact Set.singleton_subset_iff

theorem singletonAtom : IsAtom (componentAtom W hi c) := by
  rw [← (liveOrder W hi).isAtom_iff, atomSupport]
  exact Set.isAtom_singleton c

theorem atomInjective : Function.Injective (componentAtom W hi) := by
  intro a b h
  have e := congrArg (liveOrder W hi) h
  rw [atomSupport, atomSupport] at e
  exact Set.singleton_injective e

theorem atomClassification : IsAtom P ↔ ∃! a, componentAtom W hi a = P := by
  constructor
  · intro h
    obtain ⟨a, ha⟩ := Set.isAtom_iff.mp (((liveOrder W hi).isAtom_iff P).mpr h)
    have e : componentAtom W hi a = P :=
      (liveOrder W hi).injective ((atomSupport W hi a).trans ha.symm)
    exact ⟨a, e, fun b hb => atomInjective W hi (hb.trans e.symm)⟩
  · rintro ⟨a, rfl, _⟩
    exact singletonAtom W hi a

def componentsEquivAtoms :
    CategoryTheory.ConnectedComponents (LocalizedContext W) ≃
      {A : SaturatedFamily W hi // IsAtom A} :=
  Equiv.ofBijective (fun a => ⟨componentAtom W hi a, singletonAtom W hi a⟩)
    ⟨fun _ _ h => atomInjective W hi (congrArg Subtype.val h), by
      intro A
      obtain ⟨a, ha, _⟩ := (atomClassification W hi A.val).mp A.property
      exact ⟨a, Subtype.ext ha⟩⟩

theorem distinctDisjoint (h : c ≠ d) :
    Disjoint (componentAtom W hi c) (componentAtom W hi d) :=
  (singletonAtom W hi c).disjoint_of_ne (singletonAtom W hi d)
    (fun e => h (atomInjective W hi e))

theorem fixedAtomic : IsAtomic (SaturatedFamily W hi) :=
  (liveOrder W hi).isAtomic_iff.mpr inferInstance

abbrev fixedAtomicBoolean : CompleteAtomicBooleanAlgebra (SaturatedFamily W hi) := by
  letI := fixedAtomic W hi
  exact CompleteBooleanAlgebra.toCompleteAtomicBooleanAlgebra

attribute [scoped instance] fixedAtomicBoolean

theorem retainedBoolean :
    (fixedAtomicBoolean W hi).toCompleteBooleanAlgebra = fixedBoolean W hi := rfl

theorem retainedCompleteLattice :
    (fixedAtomicBoolean W hi).toCompleteBooleanAlgebra.toCompleteLattice =
      fixedLattice W hi := retainedLattice W hi

theorem atomSup : sSup {A : SaturatedFamily W hi | IsAtom A ∧ A ≤ P} = P :=
  sSup_atoms_le_eq P

theorem uniqueAtomSet (S : Set (SaturatedFamily W hi)) (h : ∀ A ∈ S, IsAtom A) :
    sSup S = P ↔ S = {A | IsAtom A ∧ A ≤ P} := by
  constructor
  · intro e
    have k := CompleteAtomicBooleanAlgebra.eq_setOf_le_sSup_and_isAtom h
    rw [e] at k
    exact k.trans (Set.ext (fun _ => and_comm))
  · intro e
    rw [e, atomSup]

theorem atomBelowJoin {ι : Sort w} (F : ι → SaturatedFamily W hi) :
    componentAtom W hi c ≤ (⨆ i, F i) ↔ ∃ i, componentAtom W hi c ≤ F i :=
  (singletonAtom W hi c).le_iSup

def assemble (S : Set (CategoryTheory.ConnectedComponents (LocalizedContext W))) :
    SaturatedFamily W hi :=
  ⨆ a : S, componentAtom W hi a.val

theorem assembleSupport (S : Set (CategoryTheory.ConnectedComponents (LocalizedContext W))) :
    liveOrder W hi (assemble W hi S) = S := by
  ext a
  rw [← atomBelow, assemble, atomBelowJoin]
  constructor
  · rintro ⟨b, h⟩
    have k := (atomBelow W hi _ a).mp h
    rw [atomSupport] at k
    exact (show a = b.val from k).symm ▸ b.property
  · intro h
    exact ⟨⟨a, h⟩, le_rfl⟩

theorem componentDecomposition : assemble W hi (liveOrder W hi P) = P :=
  (liveOrder W hi).injective (assembleSupport W hi _)

theorem uniqueDecomposition : ∃! S, assemble W hi S = P := by
  refine ⟨liveOrder W hi P, componentDecomposition W hi P, ?_⟩
  intro S h
  exact (assembleSupport W hi S).symm.trans (congrArg (liveOrder W hi) h)

variable (x : C)

def detectorSingleton : WeightedFamily W :=
  ⟨fun R => R = detector W x, by
    intro R h
    subst R
    exact detectorLift W x⟩

theorem detectorBelow :
    componentAtom W hi (CategoryTheory.ConnectedComponents.mk (W.Q.obj x)) ≤ P ↔
      P.val.val (detector W x) :=
  (atomBelow W hi P _).trans (liveAt W hi P x)

theorem singletonGeneratesAtom :
    saturation W hi (detectorSingleton W x) =
      (componentAtom W hi (CategoryTheory.ConnectedComponents.mk (W.Q.obj x))).val := by
  let A := componentAtom W hi (CategoryTheory.ConnectedComponents.mk (W.Q.obj x))
  have h : detectorSingleton W x ≤ A.val := by
    intro R r
    change R = detector W x at r
    subst R
    exact (detectorBelow W hi A x).mp le_rfl
  apply le_antisymm ((monotoneSaturation W hi h).trans A.property.le)
  let B : SaturatedFamily W hi :=
    ⟨saturation W hi (detectorSingleton W x), idempotentSaturation W hi _⟩
  exact (detectorBelow W hi B x).mpr (extensive W hi (detectorSingleton W x) _ rfl)

theorem detectorClosureIff (y : C) :
    saturation W hi (detectorSingleton W x) = saturation W hi (detectorSingleton W y) ↔
      CategoryTheory.ConnectedComponents.mk (W.Q.obj x) =
        CategoryTheory.ConnectedComponents.mk (W.Q.obj y) := by
  rw [singletonGeneratesAtom, singletonGeneratesAtom]
  exact ⟨fun h => atomInjective W hi (Subtype.ext h),
    fun h => congrArg (fun a => (componentAtom W hi a).val) h⟩

theorem everyAtomGenerated (h : IsAtom P) :
    ∃ y : C, saturation W hi (detectorSingleton W y) = P.val := by
  obtain ⟨a, ha, _⟩ := (atomClassification W hi P).mp h
  obtain ⟨z, hz⟩ := Quotient.exists_rep a
  obtain ⟨y, hy⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op z))
  have e : W.Q.obj y = z := congrArg (fun t => t.unop.unop) hy
  have k : CategoryTheory.ConnectedComponents.mk (W.Q.obj y) = a := by
    rw [e]
    exact hz
  refine ⟨y, ?_⟩
  rw [singletonGeneratesAtom, k, ha]

end
#print axioms componentAtom
#print axioms atomSupport
#print axioms atomBelow
#print axioms singletonAtom
#print axioms atomInjective
#print axioms atomClassification
#print axioms componentsEquivAtoms
#print axioms distinctDisjoint
#print axioms fixedAtomic
#print axioms fixedAtomicBoolean
#print axioms retainedBoolean
#print axioms retainedCompleteLattice
#print axioms atomSup
#print axioms uniqueAtomSet
#print axioms atomBelowJoin
#print axioms assemble
#print axioms assembleSupport
#print axioms componentDecomposition
#print axioms uniqueDecomposition
#print axioms detectorSingleton
#print axioms detectorBelow
#print axioms singletonGeneratesAtom
#print axioms detectorClosureIff
#print axioms everyAtomGenerated
end KUOS.Architecture.DependentOriginationEtaV71
