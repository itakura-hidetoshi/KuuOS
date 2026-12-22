import KUOS.Architecture.DependentOriginationEtaV63

/-! Actual cocontinuous restriction for arbitrary presentations of the same topology.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV64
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
universe u w v t

section Change
variable {L : Type u} [Category.{u} L]
  (J : GrothendieckTopology L) (hi : ∀ {x y : L} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} L)

theorem matchesReadIff : matchesAtlas J A ↔ readSite hi A.generatedTopology = J := by
  rw [matchesGenerated J hi A]
  constructor
  · intro h
    rw [h, readGenerated J hi]
  · intro h
    rw [← h]
    exact (generateRead hi A.generatedTopology).symm

theorem readMatches : matchesAtlas (readSite hi A.generatedTopology) A :=
  (matchesReadIff _ hi A).mpr rfl

include hi in
theorem commonTopology (A' : RefinementAtlas.{u,u,v} L)
    (m : matchesAtlas J A) (m' : matchesAtlas J A') :
    A.generatedTopology = A'.generatedTopology :=
  ((matchesGenerated J hi A).mp m).trans ((matchesGenerated J hi A').mp m').symm

/-- Equality of topologies suffices. No chosen equivalence of chart indices is used. -/
def changeSite (B D : GrothendieckTopology Lᵒᵖ) (e : B = D) : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack B) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack D) => x.val)) := by
  subst D
  exact Pseudofunctor.id _

variable (B D K : GrothendieckTopology Lᵒᵖ)
  (e : B = D) (d : D = K) (E : Type t) [Bicategory.{u,u} E]

theorem changeTrans : (changeSite B D e).comp (changeSite D K d) =
    changeSite B K (e.trans d) := by
  subst K
  subst D
  exact leftIdentityEq (Pseudofunctor.id _)

theorem changeReturn : (changeSite B D e).comp (changeSite D B e.symm) =
    Pseudofunctor.id _ := by
  subst D
  exact leftIdentityEq (Pseudofunctor.id _)

theorem changeWeighted {I : Type u} [Category.{u} I]
    (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack B) => x.val)))
    (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (X : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack B) => x.val))) (c : P ⟶ targetLegs F X) :
    NativePreserved F P (changeSite B D e) X c ↔ NativeUniversal F P X c :=
  weightedIff _ (changeSite D B e.symm)
    (strictCriterion _ _ (changeReturn B D e) (changeReturn D B e.symm))
    (changeReturn D B e.symm) F P X c

def changePull := restrictedPull
  (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack B) => x.val)) E => NativeCocont X)
  (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack D) => x.val)) E => NativeCocont X)
  (changeSite B D e)
  (fun X => (cocontTransportIff _ _ (changeReturn B D e) (changeReturn D B e.symm) X).mpr)

theorem changePullId : changePull B B rfl E = Pseudofunctor.id _ := by
  unfold changePull
  apply restrictedId
  rfl

theorem changePullTrans : (changePull D K d E).comp (changePull B D e E) =
    changePull B K (e.trans d) E := by
  subst K
  subst D
  rw [changePullId, leftIdentityEq]

theorem changePullReturn : (changePull B D e E).comp (changePull D B e.symm E) =
    Pseudofunctor.id _ := by
  subst D
  rw [changePullId, leftIdentityEq]

theorem changePullCriterion : LocalAndEssential (changePull B D e E) :=
  strictCriterion _ _ (changePullReturn B D e E) (changePullReturn D B e.symm E)
end Change

section Actual
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (B D : GrothendieckTopology (LocalizedContext W)ᵒᵖ)
  (e : B = (liveAtlas J).generatedTopology) (d : D = (liveAtlas J).generatedTopology)

def presentedEta : Pseudofunctor (LocallyDiscrete C) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack B) => x.val)) := by
  subst B
  exact chartEta W J hi

theorem presentedAdmits (X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack B) => x.val)) Cat.{u,u})
    (h : NativeCocont X) :
    rawAdmissible W J ((presentedEta W J hi B e).comp X) := by
  subst B
  exact chartAdmits W J hi X h

def presentedRes := restrictedPull (rawAdmissible W J)
  (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack B) => x.val)) Cat.{u,u} => NativeCocont X)
  (presentedEta W J hi B e) (presentedAdmits W J hi B e)

theorem presentedEtaChange :
    (presentedEta W J hi B e).comp (changeSite B D (e.trans d.symm)) =
      presentedEta W J hi D d := by
  subst B
  subst D
  exact rightIdentity (chartEta W J hi)

theorem presentedResChange :
    (changePull B D (e.trans d.symm) Cat.{u,u}).comp (presentedRes W J hi B e) =
      presentedRes W J hi D d := by
  subst B
  subst D
  rw [changePullId, leftIdentityEq]

theorem presentedResEq :
    presentedRes W J hi B e =
      (changePull (liveAtlas J).generatedTopology B e.symm Cat.{u,u}).comp
        ((chartPull J hi Cat.{u,u}).comp (siteRes W J hi)) := by
  subst B
  rw [changePullId, leftIdentityEq]
  exact chartResEq W J hi

theorem presentedCriterion : LocalAndEssential (presentedRes W J hi B e) := by
  subst B
  exact (chartUniversal W J hi).1

def presentedWhitehead := whiteheadOfCriterion (presentedRes W J hi B e)
  (presentedCriterion W J hi B e)
def presentedReverse := reversePseudo (presentedWhitehead W J hi B e)
def presentedCoherent := coherent (presentedWhitehead W J hi B e)

variable (A : RefinementAtlas.{u,u,w} (LocalizedContext W)) (m : matchesAtlas J A)

def atlasEta := presentedEta W J hi A.generatedTopology ((matchesGenerated J hi A).mp m)
def atlasRes := presentedRes W J hi A.generatedTopology ((matchesGenerated J hi A).mp m)
def atlasReverse := presentedReverse W J hi A.generatedTopology ((matchesGenerated J hi A).mp m)
def atlasCoherent := presentedCoherent W J hi A.generatedTopology ((matchesGenerated J hi A).mp m)

theorem atlasResEq :
    atlasRes W J hi A m =
      (changePull (liveAtlas J).generatedTopology A.generatedTopology
        ((matchesGenerated J hi A).mp m).symm Cat.{u,u}).comp
          ((chartPull J hi Cat.{u,u}).comp (siteRes W J hi)) :=
  presentedResEq W J hi A.generatedTopology ((matchesGenerated J hi A).mp m)

theorem atlasComparison (A' : RefinementAtlas.{u,u,v} (LocalizedContext W))
    (m' : matchesAtlas J A') :
    (atlasEta W J hi A m).comp
      (changeSite _ _ (commonTopology J hi A A' m m')) = atlasEta W J hi A' m' ∧
    (changePull _ _ (commonTopology J hi A A' m m') Cat.{u,u}).comp
      (atlasRes W J hi A m) = atlasRes W J hi A' m' :=
  ⟨presentedEtaChange W J hi _ _ ((matchesGenerated J hi A).mp m)
      ((matchesGenerated J hi A').mp m'),
    presentedResChange W J hi _ _ ((matchesGenerated J hi A).mp m)
      ((matchesGenerated J hi A').mp m')⟩

theorem atlasUniversal :
    LocalAndEssential (atlasRes W J hi A m) ∧
    LocalAndEssential (atlasReverse W J hi A m) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (atlasRes W J hi A m) (atlasReverse W J hi A m)),
      i.hom = (atlasCoherent W J hi A m).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (atlasReverse W J hi A m) (atlasRes W J hi A m))
        (Pseudofunctor.id _),
      j.hom = (atlasCoherent W J hi A m).datum.base.counit) ∧
    ForwardSwallowtailPredicate (atlasCoherent W J hi A m).datum
      (atlasCoherent W J hi A m).forwardInterchanger ∧
    ReverseSwallowtailPredicate (atlasCoherent W J hi A m).datum
      (atlasCoherent W J hi A m).reverseInterchanger := by
  have transfer (T : GrothendieckTopology (LocalizedContext W)ᵒᵖ)
      (h : T = (liveAtlas J).generatedTopology) :
    LocalAndEssential (presentedRes W J hi T h) ∧
    LocalAndEssential (presentedReverse W J hi T h) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (presentedRes W J hi T h) (presentedReverse W J hi T h)),
      i.hom = (presentedCoherent W J hi T h).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (presentedReverse W J hi T h) (presentedRes W J hi T h))
        (Pseudofunctor.id _),
      j.hom = (presentedCoherent W J hi T h).datum.base.counit) ∧
    ForwardSwallowtailPredicate (presentedCoherent W J hi T h).datum
      (presentedCoherent W J hi T h).forwardInterchanger ∧
    ReverseSwallowtailPredicate (presentedCoherent W J hi T h).datum
      (presentedCoherent W J hi T h).reverseInterchanger := by
    subst T
    exact chartUniversal W J hi
  exact transfer _ ((matchesGenerated J hi A).mp m)

theorem intrinsicCriterion :
    LocalAndEssential (atlasRes W (readSite hi A.generatedTopology) hi A (readMatches hi A)) :=
  (atlasUniversal W _ hi A (readMatches hi A)).1
end Actual

end
#print axioms matchesReadIff
#print axioms readMatches
#print axioms commonTopology
#print axioms changeSite
#print axioms changeTrans
#print axioms changeReturn
#print axioms changeWeighted
#print axioms changePull
#print axioms changePullId
#print axioms changePullTrans
#print axioms changePullReturn
#print axioms changePullCriterion
#print axioms presentedEta
#print axioms presentedAdmits
#print axioms presentedRes
#print axioms presentedEtaChange
#print axioms presentedResChange
#print axioms presentedResEq
#print axioms presentedCriterion
#print axioms presentedWhitehead
#print axioms presentedReverse
#print axioms presentedCoherent
#print axioms atlasEta
#print axioms atlasRes
#print axioms atlasReverse
#print axioms atlasCoherent
#print axioms atlasResEq
#print axioms atlasComparison
#print axioms atlasUniversal
#print axioms intrinsicCriterion
end KUOS.Architecture.DependentOriginationEtaV64
