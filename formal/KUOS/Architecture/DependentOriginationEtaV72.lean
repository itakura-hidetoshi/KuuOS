import KUOS.Architecture.DependentOriginationEtaV71
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Contravariant transport on saturated families and the fibres of atoms.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV72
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

variable {C D E : Type u} [Category.{u} C] [Category.{u} D] [Category.{u} E]
  (W : MorphismProperty C) (V : MorphismProperty D) (U : MorphismProperty E)
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (G : LocalizedContext W ⥤ LocalizedContext V)
  (H : LocalizedContext V ⥤ LocalizedContext U)
  (P : SaturatedFamily V hj)

/-- Transport the whole evaluated family by the inverse image of its live components. -/
def pullFamily : CompleteLatticeHom (SaturatedFamily V hj) (SaturatedFamily W hi) :=
  (liveOrder W hi).symm.toCompleteLatticeHom.comp
    ((CompleteLatticeHom.setPreimage G.mapConnectedComponents).comp
      (liveOrder V hj).toCompleteLatticeHom)

theorem pullSupport :
    liveOrder W hi (pullFamily W V hi hj G P) =
      G.mapConnectedComponents ⁻¹' liveOrder V hj P :=
  (liveOrder W hi).apply_symm_apply _

theorem pullSup {ι : Sort w} (F : ι → SaturatedFamily V hj) :
    pullFamily W V hi hj G (⨆ i, F i) = ⨆ i, pullFamily W V hi hj G (F i) :=
  map_iSup (pullFamily W V hi hj G) F

theorem pullInf {ι : Sort w} (F : ι → SaturatedFamily V hj) :
    pullFamily W V hi hj G (⨅ i, F i) = ⨅ i, pullFamily W V hi hj G (F i) :=
  map_iInf (pullFamily W V hi hj G) F

theorem pullComplement :
    pullFamily W V hi hj G Pᶜ = (pullFamily W V hi hj G P)ᶜ := by
  apply (liveOrder W hi).injective
  change liveOrder W hi (pullFamily W V hi hj G (oppositeFamily V hj P)) =
    liveOrder W hi (oppositeFamily W hi (pullFamily W V hi hj G P))
  rw [pullSupport, liveOpposite, liveOpposite, pullSupport]
  rfl

theorem pullReconstruction :
    reconstruct W (pullFamily W V hi hj G P).val.val =
      alongProfile G (reconstruct V P.val.val) := by
  apply profileExt hi
  intro z
  rw [alongEmpty]
  have h : CategoryTheory.ConnectedComponents.mk z ∈ liveOrder W hi (pullFamily W V hi hj G P) ↔
      CategoryTheory.ConnectedComponents.mk (G.obj z) ∈ liveOrder V hj P := by
    rw [pullSupport]
    rfl
  change (⊥ : Sieve z) ∉ reconstruct W (pullFamily W V hi hj G P).val.val z ↔
    (⊥ : Sieve (G.obj z)) ∉ reconstruct V P.val.val (G.obj z) at h
  exact not_iff_not.mp h

theorem fixedExt {A B : SaturatedFamily W hi}
    (h : reconstruct W A.val.val = reconstruct W B.val.val) : A = B := by
  apply Subtype.ext
  exact A.property.symm.trans (((sameClosureIff W hi A.val B.val).mpr h).trans B.property)

theorem pullIdentity (A : SaturatedFamily W hi) :
    pullFamily W W hi hi (𝟭 _) A = A := by
  apply fixedExt W hi
  rw [pullReconstruction, alongIdentity hi]

theorem pullComposition (A : SaturatedFamily U hk) :
    pullFamily W U hi hk (G ⋙ H) A =
      pullFamily W V hi hj G (pullFamily V U hj hk H A) := by
  apply fixedExt W hi
  rw [pullReconstruction, pullReconstruction, pullReconstruction, alongComposition hi]

theorem pullIso {G' : LocalizedContext W ⥤ LocalizedContext V} (e : G ≅ G') :
    pullFamily W V hi hj G = pullFamily W V hi hj G' := by
  apply CompleteLatticeHom.ext
  intro A
  apply fixedExt W hi
  rw [pullReconstruction, pullReconstruction, alongIso hi e]

theorem pullClassified (K : GrothendieckTopology (LocalizedContext V)) :
    pullFamily W V hi hj G (closedClassification V hj (OrderDual.toDual K)) =
      closedClassification W hi (OrderDual.toDual (alongProfile G K)) := by
  apply fixedExt W hi
  rw [pullReconstruction]
  change alongProfile G (reconstruct V (rawAdmissible V K)) =
    reconstruct W (rawAdmissible W (alongProfile G K))
  rw [reconstructAdmissible V K hj, reconstructAdmissible W _ hi]

theorem pullEvaluation (F : C ⥤ D) (e : W.Q ⋙ G ≅ F ⋙ V.Q) (x : C) :
    (pullFamily W V hi hj G P).val.val (detector W x) ↔ P.val.val (detector V (F.obj x)) := by
  rw [← liveAt W hi, ← liveAt V hj, pullSupport]
  change CategoryTheory.ConnectedComponents.mk (G.obj (W.Q.obj x)) ∈ liveOrder V hj P ↔ _
  have k : CategoryTheory.ConnectedComponents.mk (G.obj (W.Q.obj x)) =
      CategoryTheory.ConnectedComponents.mk (V.Q.obj (F.obj x)) := by
    apply Quotient.sound
    exact Zigzag.of_hom (e.hom.app x)
  rw [k]

variable (a : CategoryTheory.ConnectedComponents (LocalizedContext W))
  (b : CategoryTheory.ConnectedComponents (LocalizedContext V))

theorem atomTest :
    componentAtom W hi a ≤ pullFamily W V hi hj G P ↔
      componentAtom V hj (G.mapConnectedComponents a) ≤ P := by
  rw [atomBelow, atomBelow, pullSupport]
  rfl

theorem atomFibre :
    pullFamily W V hi hj G (componentAtom V hj b) =
      assemble W hi {x | G.mapConnectedComponents x = b} := by
  apply (liveOrder W hi).injective
  rw [pullSupport, atomSupport, assembleSupport]
  rfl

theorem atomIncidence :
    componentAtom W hi a ≤ pullFamily W V hi hj G (componentAtom V hj b) ↔
      G.mapConnectedComponents a = b := by
  rw [atomTest, atomBelow, atomSupport]
  rfl

theorem atomVanishes :
    pullFamily W V hi hj G (componentAtom V hj b) = ⊥ ↔
      ¬ ∃ x, G.mapConnectedComponents x = b := by
  rw [← (liveOrder W hi).injective.eq_iff, pullSupport, atomSupport, map_bot]
  constructor
  · intro h
    rintro ⟨x, hx⟩
    have m : x ∈ G.mapConnectedComponents ⁻¹' ({b} : Set _) := hx
    rw [h] at m
    exact m
  · intro h
    apply Set.eq_empty_iff_forall_notMem.mpr
    exact fun x hx => h ⟨x, hx⟩

theorem atomPreserved :
    IsAtom (pullFamily W V hi hj G (componentAtom V hj b)) ↔
      ∃! x, G.mapConnectedComponents x = b := by
  rw [← (liveOrder W hi).isAtom_iff, pullSupport, atomSupport, Set.isAtom_iff]
  constructor
  · rintro ⟨x, hx⟩
    have k (y) : G.mapConnectedComponents y = b ↔ y = x :=
      Set.ext_iff.mp hx y
    exact ⟨x, (k x).mpr rfl, fun y => (k y).mp⟩
  · rintro ⟨x, hx, h⟩
    refine ⟨x, Set.ext fun y => ?_⟩
    change G.mapConnectedComponents y = b ↔ y = x
    exact ⟨h y, fun e => e.symm ▸ hx⟩

theorem allAtomsIff :
    (∀ A : SaturatedFamily V hj, IsAtom A → IsAtom (pullFamily W V hi hj G A)) ↔
      Function.Bijective G.mapConnectedComponents := by
  constructor
  · intro h
    have k (y) := (atomPreserved W V hi hj G y).mp (h _ (singletonAtom V hj y))
    exact ⟨fun x y e => (k _).unique e rfl, fun y => (k y).exists⟩
  · rintro ⟨inj, sur⟩ A hA
    obtain ⟨y, rfl, _⟩ := (atomClassification V hj A).mp hA
    obtain ⟨x, hx⟩ := sur y
    exact (atomPreserved W V hi hj G y).mpr ⟨x, hx, fun z hz => inj (hz.trans hx.symm)⟩

end
#print axioms pullFamily
#print axioms pullSupport
#print axioms pullSup
#print axioms pullInf
#print axioms pullComplement
#print axioms pullReconstruction
#print axioms fixedExt
#print axioms pullIdentity
#print axioms pullComposition
#print axioms pullIso
#print axioms pullClassified
#print axioms pullEvaluation
#print axioms atomTest
#print axioms atomFibre
#print axioms atomIncidence
#print axioms atomVanishes
#print axioms atomPreserved
#print axioms allAtomsIff
end KUOS.Architecture.DependentOriginationEtaV72
