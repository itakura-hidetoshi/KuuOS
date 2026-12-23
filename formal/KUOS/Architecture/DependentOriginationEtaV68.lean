import KUOS.Architecture.DependentOriginationEtaV67
import Mathlib.Order.Closure

/-! Galois insertion and classification of closed families of weighted systems.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV68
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

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

/-- Families ordered by inclusion. Membership carries the v58 lift condition. -/
abbrev WeightedFamily := ↥(Set.Iic (weightedLift W))

def recoverOrder (P : WeightedFamily W) :
    OrderDual (GrothendieckTopology (LocalizedContext W)) :=
  OrderDual.toDual (reconstruct W P.val)

def admissibleFamily (D : OrderDual (GrothendieckTopology (LocalizedContext W))) :
    WeightedFamily W :=
  ⟨rawAdmissible W (OrderDual.ofDual D), fun _ h => h.2⟩

include hi in
theorem familyConnection : GaloisConnection (recoverOrder W) (admissibleFamily W) := by
  intro P D
  exact admissibleAdjunction W (OrderDual.ofDual D) hi P.val P.property

include hi in
theorem siteRoundtrip (D : OrderDual (GrothendieckTopology (LocalizedContext W))) :
    recoverOrder W (admissibleFamily W D) = D :=
  congrArg OrderDual.toDual (reconstructAdmissible W (OrderDual.ofDual D) hi)

def familyInsertion : GaloisInsertion (recoverOrder W) (admissibleFamily W) :=
  (familyConnection W hi).toGaloisInsertion (fun D => (siteRoundtrip W hi D).ge)

def saturation : ClosureOperator (WeightedFamily W) :=
  (familyConnection W hi).closureOperator

variable (P T : WeightedFamily W)
  (D : OrderDual (GrothendieckTopology (LocalizedContext W)))

theorem saturationValue :
    (saturation W hi P).val = rawAdmissible W (reconstruct W P.val) := rfl

theorem extensive : P ≤ saturation W hi P :=
  (saturation W hi).le_closure P

theorem monotoneSaturation : Monotone (saturation W hi) :=
  (saturation W hi).monotone

theorem idempotentSaturation : saturation W hi (saturation W hi P) = saturation W hi P :=
  (saturation W hi).idempotent P

theorem sameSite : recoverOrder W (saturation W hi P) = recoverOrder W P :=
  siteRoundtrip W hi (recoverOrder W P)

theorem leastAdmissible :
    saturation W hi P ≤ admissibleFamily W D ↔ P ≤ admissibleFamily W D := by
  refine ((familyConnection W hi) (saturation W hi P) D).symm.trans ?_
  rw [sameSite]
  exact (familyConnection W hi) P D

theorem fixedAdmissible :
    saturation W hi (admissibleFamily W D) = admissibleFamily W D :=
  congrArg (admissibleFamily W) (siteRoundtrip W hi D)

theorem fixedIff :
    saturation W hi P = P ↔ ∃! B, admissibleFamily W B = P := by
  constructor
  · intro h
    refine ⟨recoverOrder W P, h, ?_⟩
    intro B k
    exact (siteRoundtrip W hi B).symm.trans (congrArg (recoverOrder W) k)
  · rintro ⟨B, h, _⟩
    rw [← h, fixedAdmissible]

theorem sameClosureIff :
    saturation W hi P = saturation W hi T ↔ reconstruct W P.val = reconstruct W T.val := by
  constructor
  · intro h
    have e := (sameSite W hi P).symm.trans
      ((congrArg (recoverOrder W) h).trans (sameSite W hi T))
    exact congrArg OrderDual.ofDual e
  · intro h
    apply Subtype.ext
    rw [saturationValue, saturationValue, h]

theorem sameSilenceIff :
    saturation W hi P = saturation W hi T ↔
      ∀ z : LocalizedContext W, silentAt W P.val z ↔ silentAt W T.val z := by
  rw [sameClosureIff]
  constructor
  · intro h z
    rw [← reconstructedEmpty, ← reconstructedEmpty, h]
  · intro h
    apply profileExt hi
    intro z
    rw [reconstructedEmpty, reconstructedEmpty]
    exact h z

def closedClassification :
    OrderDual (GrothendieckTopology (LocalizedContext W)) ≃o
      {S : WeightedFamily W // saturation W hi S = S} where
  toFun B := ⟨admissibleFamily W B, fixedAdmissible W hi B⟩
  invFun S := recoverOrder W S.val
  left_inv := siteRoundtrip W hi
  right_inv S := Subtype.ext S.property
  map_rel_iff' := by
    intro B E
    change admissibleFamily W B ≤ admissibleFamily W E ↔ B ≤ E
    exact admissibleOrder W (OrderDual.ofDual B) (OrderDual.ofDual E) hi

/-- The opposite site carries the actual generated topology of an atlas. -/
def generatedClassification :
    OrderDual (GrothendieckTopology (LocalizedContext W)ᵒᵖ) ≃o
      {S : WeightedFamily W // saturation W hi S = S} :=
  (siteOrder hi).symm.dual.trans (closedClassification W hi)

variable (J : GrothendieckTopology (LocalizedContext W))

def detectorFamily : WeightedFamily W :=
  ⟨fun R => ∃ x : C, rawAdmissible W J (detector W x) ∧ R = detector W x, by
    intro R h
    obtain ⟨x, r, rfl⟩ := h
    exact r.2⟩

theorem detectorsGenerate :
    saturation W hi (detectorFamily W J) = admissibleFamily W (OrderDual.toDual J) := by
  apply Subtype.ext
  rw [saturationValue]
  exact congrArg (rawAdmissible W) (reconstructDetectors W J hi)

variable (A : RefinementAtlas.{u,u,w} (LocalizedContext W)) (ma : matchesAtlas J A)

include ma in
theorem generatedValue :
    ((generatedClassification W hi) (OrderDual.toDual A.generatedTopology)).val =
      admissibleFamily W (OrderDual.toDual J) := by
  rw [(matchesGenerated J hi A).mp ma]
  exact congrArg (fun B => admissibleFamily W (OrderDual.toDual B)) (readGenerated J hi)

theorem generatedRealizations (R : RawHigherContextualSystem.{u,u,u,u} (Context := C)) :
    ((generatedClassification W hi) (OrderDual.toDual A.generatedTopology)).val.val R ↔
      realizes W J hi R A ma := by
  rw [generatedValue W hi J A ma]
  exact (realizesIff W J hi R A ma).symm

end
#print axioms WeightedFamily
#print axioms recoverOrder
#print axioms admissibleFamily
#print axioms familyConnection
#print axioms siteRoundtrip
#print axioms familyInsertion
#print axioms saturation
#print axioms saturationValue
#print axioms extensive
#print axioms monotoneSaturation
#print axioms idempotentSaturation
#print axioms sameSite
#print axioms leastAdmissible
#print axioms fixedAdmissible
#print axioms fixedIff
#print axioms sameClosureIff
#print axioms sameSilenceIff
#print axioms closedClassification
#print axioms generatedClassification
#print axioms detectorFamily
#print axioms detectorsGenerate
#print axioms generatedValue
#print axioms generatedRealizations
end KUOS.Architecture.DependentOriginationEtaV68
