import KUOS.Architecture.DependentOriginationEtaV83
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Recovery of markings from contextual systems and the loss under groupoid localization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV84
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
section Recovery
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (P : RawHigherContextualSystem.{u,u,u,u} (Context := C) → Prop)

def observed : MorphismProperty C :=
  fun _ _ f => ∀ R, P R → (R.map f.toLoc).toFunctor.IsEquivalence

def localizedMarks : MorphismProperty C :=
  fun _ _ f => IsIso (W.Q.map f)

def factors (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) : Prop :=
  HasHigherLocalizationFactorization (W := W) R

theorem observationOrder :
    W ≤ observed P ↔ ∀ R, P R → IsHigherWAdmissible W R :=
  ⟨fun h R hR _ _ f hf => h f hf R hR, fun h _ _ f hf R hR => h R hR f hf⟩

theorem marksIncluded : W ≤ localizedMarks W := by
  intro x y f hf
  exact (Localization.Construction.wIso f hf).isIso_hom

theorem saturationOrder (V : MorphismProperty C) :
    localizedMarks W ≤ localizedMarks V ↔ W ≤ localizedMarks V := by
  refine ⟨fun h => le_trans (marksIncluded W) h, ?_⟩
  intro h x y f hf
  have k : W.IsInvertedBy V.Q := fun _ _ a ha => h a ha
  let F := Localization.lift V.Q k W.Q
  let e : W.Q ⋙ F ≅ V.Q := Localization.fac V.Q k W.Q
  haveI : IsIso (W.Q.map f) := hf
  have eq : V.Q.map f = e.inv.app x ≫ F.map (W.Q.map f) ≫ e.hom.app y := by
    change V.Q.map f = e.inv.app x ≫ (W.Q ⋙ F).map f ≫ e.hom.app y
    rw [e.hom.naturality, e.inv_hom_id_app_assoc]
  change IsIso (V.Q.map f)
  rw [eq]
  infer_instance

theorem saturationFixed : localizedMarks (localizedMarks W) = localizedMarks W :=
  le_antisymm ((saturationOrder _ W).mpr le_rfl) (marksIncluded _)

theorem diagramIso {L : Type u} [Category.{u} L]
    (F : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) {x y : L} (i : x ≅ y) :
    (F.map i.hom.toLoc).toFunctor.IsEquivalence := by
  have a : i.hom.toLoc ≫ i.inv.toLoc = 𝟙 (LocallyDiscrete.mk x) :=
    congrArg (fun f : x ⟶ x => f.toLoc) i.hom_inv_id
  have b : i.inv.toLoc ≫ i.hom.toLoc = 𝟙 (LocallyDiscrete.mk y) :=
    congrArg (fun f : y ⟶ y => f.toLoc) i.inv_hom_id
  let E : CategoryTheory.Equivalence (F.obj ⟨x⟩) (F.obj ⟨y⟩) :=
    CategoryTheory.Equivalence.mk (F.map i.hom.toLoc).toFunctor (F.map i.inv.toLoc).toFunctor
      (Cat.Hom.toNatIso ((F.mapId ⟨x⟩).symm ≪≫ F.mapComp' _ _ _ a))
      (Cat.Hom.toNatIso ((F.mapComp' _ _ _ b).symm ≪≫ F.mapId ⟨y⟩))
  exact E.isEquivalence_functor

theorem factorSound : localizedMarks W ≤ observed (factors W) := by
  intro x y f hf R hR
  obtain ⟨L⟩ := hR
  haveI : IsIso (W.Q.map f) := hf
  let g := (higherPresentationUnitFunctor W).map f
  haveI : IsIso g := by
    change IsIso ((opOp (LocalizedContext W)).map (W.Q.map f))
    infer_instance
  haveI := L.comparison_isEquivalence x
  haveI := L.comparison_isEquivalence y
  haveI : ((restrictHigherLocalizedSystem W L.lift).map f.toLoc).toFunctor.IsEquivalence :=
    diagramIso L.lift (asIso g)
  haveI : ((L.comparison.app ⟨x⟩).toFunctor ⋙ (R.map f.toLoc).toFunctor).IsEquivalence :=
    (CategoryTheory.Functor.isEquivalence_iff_of_iso
      (Cat.Hom.toNatIso (L.comparison.naturality f.toLoc))).mp
      (inferInstance : (((restrictHigherLocalizedSystem W L.lift).map f.toLoc).toFunctor ⋙
        (L.comparison.app ⟨y⟩).toFunctor).IsEquivalence)
  exact CategoryTheory.Functor.isEquivalence_of_comp_left
    (L.comparison.app ⟨x⟩).toFunctor (R.map f.toLoc).toFunctor

/-- Only the representable systems at the two endpoints are required. -/
theorem endpointTest {x y : C} (f : x ⟶ y) :
    localizedMarks W f ↔
      ((detector W x).map f.toLoc).toFunctor.IsEquivalence ∧
      ((detector W y).map f.toLoc).toFunctor.IsEquivalence := by
  constructor
  · intro h
    have d (z : C) : factors W (detector W z) := by
      obtain ⟨L,_⟩ := detectorLift W z
      exact ⟨L⟩
    exact ⟨factorSound W f h _ (d x),factorSound W f h _ (d y)⟩
  · rintro ⟨hx,hy⟩
    let G := ((detector W y).map f.toLoc).toFunctor
    let F := ((detector W x).map f.toLoc).toFunctor
    haveI : G.IsEquivalence := hy
    haveI : F.IsEquivalence := hx
    let t : Discrete (W.Q.obj y ⟶ W.Q.obj y) := Discrete.mk (𝟙 _)
    let g : W.Q.obj y ⟶ W.Q.obj x := (G.objPreimage t).as
    have k : g ≫ W.Q.map f = 𝟙 _ :=
      congrArg Discrete.as (obj_ext_of_isDiscrete (G.objObjPreimageIso t).hom)
    have e : F.obj (Discrete.mk (W.Q.map f ≫ g)) = F.obj (Discrete.mk (𝟙 _)) := by
      change Discrete.mk ((W.Q.map f ≫ g) ≫ W.Q.map f) = Discrete.mk (𝟙 _ ≫ W.Q.map f)
      rw [Category.assoc,k,Category.comp_id,Category.id_comp]
    have l : W.Q.map f ≫ g = 𝟙 _ :=
      congrArg Discrete.as (obj_ext_of_isDiscrete (F.preimage (eqToHom e)))
    exact ⟨⟨g,l,k⟩⟩

theorem observedFactors : observed (factors W) = localizedMarks W := by
  refine le_antisymm ?_ (factorSound W)
  intro x y f h
  have d (z : C) : factors W (detector W z) := by
    obtain ⟨L,_⟩ := detectorLift W z
    exact ⟨L⟩
  exact (endpointTest W f).mpr ⟨h _ (d x),h _ (d y)⟩

theorem factorRecovery : observed (factors W) = W ↔ localizedMarks W = W := by
  rw [observedFactors]

theorem familyRecovery (sound : ∀ R, P R → factors W R) :
    observed P = W ↔ localizedMarks W = W ∧
      ∀ ⦃x y : C⦄ (f : x ⟶ y), ¬ localizedMarks W f →
        ∃ R, P R ∧ ¬ (R.map f.toLoc).toFunctor.IsEquivalence := by
  have inc : localizedMarks W ≤ observed P :=
    fun _ _ f hf R hR => factorSound W f hf R (sound R hR)
  constructor
  · intro e
    have k : localizedMarks W = W := le_antisymm (inc.trans e.le) (marksIncluded W)
    refine ⟨k, ?_⟩
    intro x y f hf
    have h : ¬ observed P f := by rw [e]; exact fun a => hf (marksIncluded W f a)
    unfold observed at h
    obtain ⟨R,z⟩ := not_forall.mp h
    exact ⟨R, Classical.not_imp.mp z⟩
  · rintro ⟨k,sep⟩
    refine le_antisymm ?_ (le_trans (marksIncluded W) inc)
    intro x y f h
    have m : localizedMarks W f := by
      by_contra b
      obtain ⟨R,hR,z⟩ := sep f b
      exact z (h R hR)
    exact (show localizedMarks W ≤ W from k.le) f m

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))

theorem atlasObservation : observed (extendsAtlas W hi A) = ⊤ := by
  apply top_unique
  intro x y f _ R hR
  exact factorSound W f (hi (W.Q.map f)) R ((imageFactor W hi A R).mp hR).2

theorem atlasRecovery : observed (extendsAtlas W hi A) = W ↔ W = ⊤ := by
  rw [atlasObservation, eq_comm]

theorem siteAndMarks :
    (∃! J : GrothendieckTopology (LocalizedContext W),
      ∀ Z, extendsAtlas W hi A Z ↔ rawAdmissible W J Z) ∧
    (observed (extendsAtlas W hi A) = W ↔ W = ⊤) :=
  ⟨uniqueSite W hi A, atlasRecovery W hi A⟩

end Recovery
open Kuu.F112.Physical

theorem physicalRecoveryMarks :
    observed (extendsAtlas physicalMarks physicalIso localizedFaceAtlas) = physicalMarks :=
  (atlasRecovery physicalMarks physicalIso localizedFaceAtlas).mpr rfl

end
#print axioms observed
#print axioms localizedMarks
#print axioms factors
#print axioms observationOrder
#print axioms marksIncluded
#print axioms saturationOrder
#print axioms saturationFixed
#print axioms diagramIso
#print axioms factorSound
#print axioms endpointTest
#print axioms observedFactors
#print axioms factorRecovery
#print axioms familyRecovery
#print axioms atlasObservation
#print axioms atlasRecovery
#print axioms siteAndMarks
#print axioms physicalRecoveryMarks
end KUOS.Architecture.DependentOriginationEtaV84
