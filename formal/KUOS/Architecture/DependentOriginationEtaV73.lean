import KUOS.Architecture.DependentOriginationEtaV72
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Quantifiers on saturated families and exact base change on components.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV73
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

variable {C D E F : Type u} [Category.{u} C] [Category.{u} D] [Category.{u} E] [Category.{u} F]
  (W : MorphismProperty C) (V : MorphismProperty D)
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (G : LocalizedContext W ⥤ LocalizedContext V)
  (P : SaturatedFamily W hi) (Q : SaturatedFamily V hj)

def existsFamily : SaturatedFamily V hj :=
  (liveOrder V hj).symm (G.mapConnectedComponents '' liveOrder W hi P)

def forallFamily : SaturatedFamily V hj :=
  (liveOrder V hj).symm {b | ∀ a, G.mapConnectedComponents a = b → a ∈ liveOrder W hi P}

theorem existsSupport :
    liveOrder V hj (existsFamily W V hi hj G P) =
      G.mapConnectedComponents '' liveOrder W hi P :=
  (liveOrder V hj).apply_symm_apply _

theorem forallSupport :
    liveOrder V hj (forallFamily W V hi hj G P) =
      {b | ∀ a, G.mapConnectedComponents a = b → a ∈ liveOrder W hi P} :=
  (liveOrder V hj).apply_symm_apply _

theorem existsAdjunction :
    GaloisConnection (existsFamily W V hi hj G) (pullFamily W V hi hj G) := by
  intro A B
  rw [← (liveOrder V hj).map_rel_iff', ← (liveOrder W hi).map_rel_iff']
  change liveOrder V hj (existsFamily W V hi hj G A) ⊆ liveOrder V hj B ↔
    liveOrder W hi A ⊆ liveOrder W hi (pullFamily W V hi hj G B)
  rw [existsSupport, pullSupport]
  exact Set.image_subset_iff

theorem forallAdjunction :
    GaloisConnection (pullFamily W V hi hj G) (forallFamily W V hi hj G) := by
  intro B A
  rw [← (liveOrder W hi).map_rel_iff', ← (liveOrder V hj).map_rel_iff']
  change liveOrder W hi (pullFamily W V hi hj G B) ⊆ liveOrder W hi A ↔
    liveOrder V hj B ⊆ liveOrder V hj (forallFamily W V hi hj G A)
  rw [forallSupport, pullSupport]
  constructor
  · intro h b hb a e
    apply h
    change G.mapConnectedComponents a ∈ liveOrder V hj B
    rw [e]
    exact hb
  · intro h a ha
    exact (show ∀ x, G.mapConnectedComponents x = G.mapConnectedComponents a → x ∈ liveOrder W hi A from h ha) a rfl

theorem existsSup {ι : Sort w} (A : ι → SaturatedFamily W hi) :
    existsFamily W V hi hj G (⨆ i, A i) = ⨆ i, existsFamily W V hi hj G (A i) :=
  (existsAdjunction W V hi hj G).l_iSup

theorem forallInf {ι : Sort w} (A : ι → SaturatedFamily W hi) :
    forallFamily W V hi hj G (⨅ i, A i) = ⨅ i, forallFamily W V hi hj G (A i) :=
  (forallAdjunction W V hi hj G).u_iInf

theorem forallDual :
    forallFamily W V hi hj G P = (existsFamily W V hi hj G Pᶜ)ᶜ := by
  apply (liveOrder V hj).injective
  change liveOrder V hj (forallFamily W V hi hj G P) =
    liveOrder V hj (oppositeFamily V hj (existsFamily W V hi hj G (oppositeFamily W hi P)))
  rw [forallSupport, liveOpposite, existsSupport, liveOpposite]
  ext b
  constructor
  · intro h
    rintro ⟨a, ha, e⟩
    exact ha (h a e)
  · intro h a e
    exact Classical.byContradiction fun ha => h ⟨a, ha, e⟩

theorem frobenius :
    existsFamily W V hi hj G (P ⊓ pullFamily W V hi hj G Q) =
      existsFamily W V hi hj G P ⊓ Q := by
  apply (liveOrder V hj).injective
  rw [existsSupport, map_inf, map_inf, existsSupport, pullSupport]
  ext b
  constructor
  · rintro ⟨a, ⟨ha, hb⟩, rfl⟩
    exact ⟨⟨a, ha, rfl⟩, hb⟩
  · rintro ⟨⟨a, ha, rfl⟩, hb⟩
    exact ⟨a, ⟨ha, hb⟩, rfl⟩

theorem emptyFibre (b : CategoryTheory.ConnectedComponents (LocalizedContext V))
    (h : ¬ ∃ a, G.mapConnectedComponents a = b) :
    ¬ componentAtom V hj b ≤ existsFamily W V hi hj G P ∧
      componentAtom V hj b ≤ forallFamily W V hi hj G P := by
  rw [atomBelow, atomBelow, existsSupport, forallSupport]
  exact ⟨fun ⟨a, _, e⟩ => h ⟨a, e⟩, fun a e => (h ⟨a, e⟩).elim⟩

variable (U : MorphismProperty E) (T : MorphismProperty F)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (hl : ∀ {x y : LocalizedContext T} (f : x ⟶ y), IsIso f)
  (H : LocalizedContext W ⥤ LocalizedContext U)
  (K : LocalizedContext V ⥤ LocalizedContext T)
  (L : LocalizedContext U ⥤ LocalizedContext T)

/-- The relation represented by (G,H) is precisely the compatible pairs.
No uniqueness of a lift is imposed. -/
def exactComponents : Prop :=
  ∀ b c, (∃ a, G.mapConnectedComponents a = b ∧ H.mapConnectedComponents a = c) ↔
    K.mapConnectedComponents b = L.mapConnectedComponents c

def existsBC : Prop :=
  ∀ B : SaturatedFamily V hj,
    existsFamily W U hi hk H (pullFamily W V hi hj G B) =
      pullFamily U T hk hl L (existsFamily V T hj hl K B)

def forallBC : Prop :=
  ∀ B : SaturatedFamily V hj,
    forallFamily W U hi hk H (pullFamily W V hi hj G B) =
      pullFamily U T hk hl L (forallFamily V T hj hl K B)

theorem existsBCIff :
    existsBC W V hi hj G U T hk hl H K L ↔ exactComponents W V G U T H K L := by
  constructor
  · intro h b c
    have e := congrArg (liveOrder U hk) (h (componentAtom V hj b))
    rw [existsSupport, pullSupport, pullSupport, existsSupport, atomSupport,
      Set.image_singleton] at e
    have k := Set.ext_iff.mp e c
    exact k.trans eq_comm
  · intro h B
    apply (liveOrder U hk).injective
    rw [existsSupport, pullSupport, pullSupport, existsSupport]
    ext c
    constructor
    · rintro ⟨a, ha, rfl⟩
      exact ⟨G.mapConnectedComponents a, ha, (h _ _).mp ⟨a, rfl, rfl⟩⟩
    · rintro ⟨b, hb, e⟩
      obtain ⟨a, rfl, ha⟩ := (h b c).mpr e
      exact ⟨a, hb, ha⟩

theorem forallBCIff :
    forallBC W V hi hj G U T hk hl H K L ↔ existsBC W V hi hj G U T hk hl H K L := by
  constructor
  · intro h B
    have e := h Bᶜ
    rw [forallDual, forallDual, pullComplement, compl_compl, compl_compl, pullComplement] at e
    exact compl_injective e
  · intro h B
    rw [forallDual, forallDual, ← pullComplement, h, pullComplement]

theorem squareCommutes (e : G ⋙ K ≅ H ⋙ L)
    (a : CategoryTheory.ConnectedComponents (LocalizedContext W)) :
    K.mapConnectedComponents (G.mapConnectedComponents a) =
      L.mapConnectedComponents (H.mapConnectedComponents a) := by
  obtain ⟨z, rfl⟩ := Quotient.exists_rep a
  apply Quotient.sound
  exact Zigzag.of_hom (e.hom.app z)

theorem beckChevalleyIff (e : G ⋙ K ≅ H ⋙ L) :
    (existsBC W V hi hj G U T hk hl H K L ∧ forallBC W V hi hj G U T hk hl H K L) ↔
      ∀ b c, K.mapConnectedComponents b = L.mapConnectedComponents c →
        ∃ a, G.mapConnectedComponents a = b ∧ H.mapConnectedComponents a = c := by
  rw [forallBCIff, and_self, existsBCIff]
  constructor
  · exact fun h b c => (h b c).mpr
  · intro h b c
    refine ⟨?_, h b c⟩
    rintro ⟨a, rfl, rfl⟩
    exact squareCommutes W V G U T H K L e a

end
#print axioms existsFamily
#print axioms forallFamily
#print axioms existsSupport
#print axioms forallSupport
#print axioms existsAdjunction
#print axioms forallAdjunction
#print axioms existsSup
#print axioms forallInf
#print axioms forallDual
#print axioms frobenius
#print axioms emptyFibre
#print axioms exactComponents
#print axioms existsBC
#print axioms forallBC
#print axioms existsBCIff
#print axioms forallBCIff
#print axioms squareCommutes
#print axioms beckChevalleyIff
end KUOS.Architecture.DependentOriginationEtaV73
