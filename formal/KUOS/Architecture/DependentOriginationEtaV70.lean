import KUOS.Architecture.DependentOriginationEtaV69
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Classification by components and Boolean structure on the v69 complete lattice.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV70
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
section Components
variable {L : Type u} [Category.{u} L]
  (hi : ∀ {x y : L} (f : x ⟶ y), IsIso f)
  (J : GrothendieckTopology L)

include hi in
theorem emptyAlong {x y : L} (f : x ⟶ y) :
    (⊥ : Sieve x) ∈ J x ↔ (⊥ : Sieve y) ∈ J y := by
  letI := hi f
  constructor
  · intro h
    simpa only [Sieve.pullback_bot] using J.pullback_stable (inv f) h
  · intro h
    simpa only [Sieve.pullback_bot] using J.pullback_stable f h

def emptyLabel : L ⥤ Discrete Prop where
  obj x := Discrete.mk ((⊥ : Sieve x) ∈ J x)
  map f := Discrete.eqToHom (propext (emptyAlong hi J f))

def emptyComponents : Set (CategoryTheory.ConnectedComponents L) :=
  CategoryTheory.ConnectedComponents.liftFunctor L (emptyLabel hi J)

theorem emptyAt (x : L) :
    CategoryTheory.ConnectedComponents.mk x ∈ emptyComponents hi J ↔ (⊥ : Sieve x) ∈ J x := Iff.rfl

variable (S : Set (CategoryTheory.ConnectedComponents L))

def componentTopology : GrothendieckTopology L :=
  fromProfile (fun x : L => CategoryTheory.ConnectedComponents.mk x ∈ S) (by
    intro x y f h
    have e : CategoryTheory.ConnectedComponents.mk x = CategoryTheory.ConnectedComponents.mk y := by
      change Quotient.mk (Zigzag.setoid L) x = Quotient.mk (Zigzag.setoid L) y
      apply Quotient.sound
      exact Zigzag.of_hom f
    exact e.symm ▸ h)

theorem componentEmpty (x : L) :
    (⊥ : Sieve x) ∈ componentTopology S x ↔ CategoryTheory.ConnectedComponents.mk x ∈ S := by
  exact ⟨fun h => Or.resolve_left h bot_ne_top, Or.inr⟩

include hi in
theorem classifySieve {x : L} (R : Sieve x) :
    R ∈ J x ↔ R = ⊤ ∨ CategoryTheory.ConnectedComponents.mk x ∈ emptyComponents hi J :=
  sieveTest J hi R

theorem topologyRoundtrip : componentTopology (emptyComponents hi J) = J :=
  profileExt hi _ _ (fun x => (componentEmpty _ x).trans (emptyAt hi J x))

theorem componentRoundtrip : emptyComponents hi (componentTopology S) = S := by
  ext c
  obtain ⟨x, h⟩ := Quotient.exists_rep c
  rw [← h]
  exact (emptyAt hi _ x).trans (componentEmpty S x)

def componentOrder : GrothendieckTopology L ≃o Set (CategoryTheory.ConnectedComponents L) where
  toFun := emptyComponents hi
  invFun := componentTopology
  left_inv := topologyRoundtrip hi
  right_inv := componentRoundtrip hi
  map_rel_iff' := by
    intro A B
    constructor
    · intro h
      exact (emptyOrder A hi B).mpr (fun x hx => h (show CategoryTheory.ConnectedComponents.mk x ∈
        emptyComponents hi A from hx))
    · intro h c
      obtain ⟨x, e⟩ := Quotient.exists_rep c
      rw [← e]
      exact fun hx => h x (show (⊥ : Sieve x) ∈ A x from hx)

def generatedComponents : GrothendieckTopology Lᵒᵖ ≃o Set (CategoryTheory.ConnectedComponents L) :=
  (siteOrder hi).symm.trans (componentOrder hi)

theorem generatedAt (B : GrothendieckTopology Lᵒᵖ) (x : L) :
    CategoryTheory.ConnectedComponents.mk x ∈ generatedComponents hi B ↔
      (⊥ : Sieve (op x)) ∈ B (op x) :=
  readEmpty hi B x

theorem atlasComponents (A : RefinementAtlas.{u,u,w} L) (ma : matchesAtlas J A) :
    generatedComponents hi A.generatedTopology = emptyComponents hi J := by
  rw [(matchesGenerated J hi A).mp ma]
  exact congrArg (emptyComponents hi) (readGenerated J hi)

theorem atlasSurjective :
    ∃ A : RefinementAtlas.{u,u,0} L, generatedComponents hi A.generatedTopology = S :=
  ⟨liveAtlas (componentTopology S),
    (atlasComponents hi _ _ (liveMatches _ hi)).trans (componentRoundtrip hi S)⟩

theorem generatedEqual (A : RefinementAtlas.{u,u,w} L) (B : RefinementAtlas.{u,u,v} L) :
    A.generatedTopology = B.generatedTopology ↔
      generatedComponents hi A.generatedTopology = generatedComponents hi B.generatedTopology :=
  (generatedComponents hi).injective.eq_iff.symm

end Components

section Families
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

/-- On the family side the coordinate records live components. -/
def liveOrder : SaturatedFamily W hi ≃o Set (CategoryTheory.ConnectedComponents (LocalizedContext W)) :=
  ((closedClassification W hi).symm.trans (componentOrder hi).dual).trans
    { toFun := fun s => (OrderDual.ofDual s)ᶜ
      invFun := fun s => OrderDual.toDual sᶜ
      left_inv := fun s => congrArg OrderDual.toDual (compl_compl (OrderDual.ofDual s))
      right_inv := fun s => compl_compl s
      map_rel_iff' := by
        intro a b
        exact compl_le_compl_iff_le }

variable (P : SaturatedFamily W hi)

theorem liveAt (x : C) :
    CategoryTheory.ConnectedComponents.mk (W.Q.obj x) ∈ liveOrder W hi P ↔ P.val.val (detector W x) := by
  change (⊥ : Sieve (W.Q.obj x)) ∉ reconstruct W P.val (W.Q.obj x) ↔ _
  rw [← detectorIff]
  exact Iff.of_eq (congrArg (fun T : WeightedFamily W => T.val (detector W x)) P.property)

theorem liveSup {ι : Sort w} (F : ι → SaturatedFamily W hi) :
    liveOrder W hi (⨆ i, F i) = ⨆ i, liveOrder W hi (F i) :=
  map_iSup (liveOrder W hi) F

theorem liveInf {ι : Sort w} (F : ι → SaturatedFamily W hi) :
    liveOrder W hi (⨅ i, F i) = ⨅ i, liveOrder W hi (F i) :=
  map_iInf (liveOrder W hi) F

def oppositeFamily : SaturatedFamily W hi :=
  (liveOrder W hi).symm (liveOrder W hi P)ᶜ

theorem liveOpposite : liveOrder W hi (oppositeFamily W hi P) = (liveOrder W hi P)ᶜ :=
  (liveOrder W hi).apply_symm_apply _

theorem reflectLiveOrder {A B : SaturatedFamily W hi}
    (h : liveOrder W hi A ≤ liveOrder W hi B) : A ≤ B :=
  (liveOrder W hi).map_rel_iff'.mp h

/-- Keep every lattice operation of v69 definitionally unchanged. -/
abbrev fixedBoolean : CompleteBooleanAlgebra (SaturatedFamily W hi) where
  __ := fixedLattice W hi
  compl := oppositeFamily W hi
  le_sup_inf := by
    intro a b c
    apply reflectLiveOrder W hi
    simp only [map_inf, map_sup]
    exact le_sup_inf
  inf_compl_le_bot := by
    intro a
    change a ⊓ oppositeFamily W hi a ≤ ⊥
    apply reflectLiveOrder W hi
    rw [map_inf, liveOpposite, map_bot]
    exact inf_compl_eq_bot'.le
  top_le_sup_compl := by
    intro a
    change ⊤ ≤ a ⊔ oppositeFamily W hi a
    apply reflectLiveOrder W hi
    rw [map_sup, liveOpposite, map_top]
    exact sup_compl_eq_top.ge

attribute [scoped instance] fixedBoolean

theorem retainedLattice :
    (fixedBoolean W hi).toCompleteLattice = fixedLattice W hi := rfl

theorem complementAt (x : C) :
    (Pᶜ).val.val (detector W x) ↔ ¬ P.val.val (detector W x) := by
  rw [← liveAt W hi Pᶜ x, ← liveAt W hi P x]
  change CategoryTheory.ConnectedComponents.mk (W.Q.obj x) ∈ liveOrder W hi (oppositeFamily W hi P) ↔ _
  rw [liveOpposite]
  rfl

theorem complementLaws :
    P ⊓ Pᶜ = ⊥ ∧ P ⊔ Pᶜ = ⊤ ∧ Pᶜᶜ = P :=
  ⟨inf_compl_eq_bot', sup_compl_eq_top, compl_compl P⟩

end Families
end
#print axioms emptyAlong
#print axioms emptyLabel
#print axioms emptyComponents
#print axioms emptyAt
#print axioms componentTopology
#print axioms componentEmpty
#print axioms classifySieve
#print axioms topologyRoundtrip
#print axioms componentRoundtrip
#print axioms componentOrder
#print axioms generatedComponents
#print axioms generatedAt
#print axioms atlasComponents
#print axioms atlasSurjective
#print axioms generatedEqual
#print axioms liveOrder
#print axioms liveAt
#print axioms liveSup
#print axioms liveInf
#print axioms oppositeFamily
#print axioms liveOpposite
#print axioms reflectLiveOrder
#print axioms fixedBoolean
#print axioms retainedLattice
#print axioms complementAt
#print axioms complementLaws
end KUOS.Architecture.DependentOriginationEtaV70
