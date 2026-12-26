import KUOS.Architecture.DependentOriginationEtaV143

/-! Site tests, coherent lifting on hom categories and strict filler fibres.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV144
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
open KUOS.Architecture.DependentOriginationEtaV52 (diagram generatorNerve phiTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves yonedaRecovery nerve weighted injections weightedUniversal leftLift liftUnit leftCocont)
open KUOS.Architecture.DependentOriginationEtaV54 (restrictedHasWeights reextension)
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence explicitForward)
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w v t l
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV114 (descentIff)
open KUOS.Architecture.DependentOriginationEtaV115 (splitIntermediate effective arrows)

open KUOS.Architecture.DependentOriginationEtaV55 (changeLegs interchange)
open KUOS.Architecture.DependentOriginationEtaV57 (chain carry compositeCriterion)
open KUOS.Architecture.DependentOriginationEtaV117 (admRestriction admCriterion admLift admExtension stackNerveOf)
open KUOS.Architecture.DependentOriginationEtaV52 (evaluate evaluationSquareAt evaluationSquare evaluationEquivalence repEvaluation)
open KUOS.Architecture.DependentOriginationEtaV53 (extensionUnit)

open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV127 (allStackWeights)
open KUOS.Architecture.DependentOriginationEtaV66 (catWeights)


open KUOS.Architecture.DependentOriginationEtaV5 (pseudoAssocEq)
open KUOS.Architecture.DependentOriginationEtaV59 (comparisonSquare)
open KUOS.Architecture.DependentOriginationEtaV65 (includeFull includeLocal includeCriterionIff)
open KUOS.Architecture.DependentOriginationEtaV114 (intermediateDescent)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions AdmissibleOnly restriction
  recoverContext extendContext presentation inverseRestriction universalCriterion
  restrictionLocal rawAdmissible)


open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV59 (precomposeEquivalence rightIdentity)
open KUOS.Architecture.DependentOriginationEtaV62 (leftIdentityEq)
open KUOS.Architecture.DependentOriginationEtaV63 (restrictedPull restrictedComp restrictedId)

open KUOS.Architecture.DependentOriginationEtaV143
section Raw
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
open KUOS.Architecture.DependentOriginationEtaV58 (presentationLocal liftComparison)
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))

  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))





open KUOS.Architecture.DependentOriginationEtaV58 (rawBoundary)
open KUOS.DependentOriginationGeneratedPointwiseChoiceV2_68
open KUOS.DependentOriginationGeneratedFactorizationV2_68
open KUOS.DependentOriginationCoherenceDefectsV2_65
open KUOS.DependentOriginationCoherentComparisonFactorizationV2_60


def onRepresentatives (D : PointwiseWAdjointEquivalenceData (W := W) R)
    (f : GeneratedHolonomyTrivial W R D) : Prop :=
  ∀ (Y : Cat.{u,u}) (x : C) (S : Sieve (W.Q.obj x)), S ∈ J (W.Q.obj x) →
    S ≠ ⊤ → S ≠ ⊥ → (targetLegs (evaluated W R D f).lift Y).IsStackFor S.arrows

theorem representativeTest (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    passes W J R D ↔ ∃ f : GeneratedHolonomyTrivial W R D,
      rawBoundary W J R ∧ onRepresentatives W J R D f := by
  constructor
  · rintro ⟨f,b,h⟩
    exact ⟨f,b,fun Y x => h Y (W.Q.obj x)⟩
  · rintro ⟨f,b,h⟩
    refine ⟨f,b,?_⟩
    intro Y z
    obtain ⟨x,hx⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op z))
    have eq : W.Q.obj x = z := congrArg (fun t => t.unop.unop) hx
    subst z
    exact h Y x

theorem extensionTest (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    (∃ f : GeneratedHolonomyTrivial W R D, rawBoundary W J R ∧ onRepresentatives W J R D f) ↔
    ∃ A : Extensions J Cat.{u,u}, Nonempty (Bicategory.Equivalence ((rawEta W J).comp A.val) R) :=
  (representativeTest W J R D).symm.trans ((passesIff W J R D).trans (rawImage W J R))
end Raw

section Sites
variable {K L : Type u} [Category.{u} K] [Category.{u} L]
  (J : GrothendieckTopology K) (T : GrothendieckTopology L)
  (E : Type w) [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (D : Pseudofunctor (Index K) (Index L))

def coverTest : Prop :=
  ∀ (F : Pseudofunctor (Index L) E), admissible F T → ∀ Y : E,
    (∀ x : K, (⊥ : Sieve x) ∈ J x →
      Nonempty ((targetLegs (D.comp F) Y).obj ⟨op x⟩ ≌ Discrete Unit)) ∧
    effective J (targetLegs (D.comp F) Y) ∧ arrows J (targetLegs (D.comp F) Y)

theorem coverIff : coverTest J T E D ↔ compatible J T E D := by
  constructor
  · intro h F a Y
    exact (descentIff J _).mpr ⟨(h F a Y).1,(splitIntermediate J _).mpr (h F a Y).2⟩
  · intro h F a Y
    obtain ⟨b,i⟩ := (descentIff J _).mp (h F a Y)
    exact ⟨b,(splitIntermediate J _).mp i⟩

def siteComparison (h : coverTest J T E D) :
    Bicategory.Equivalence
      ((transfer J T E hc D ((coverIff J T E D).mp h)).comp (restriction J E))
      (route J T E D ((coverIff J T E D).mp h)) :=
  baseSquare J T E hc D ((coverIff J T E D).mp h)

theorem siteComposition {M : Type u} [Category.{u} M] (S : GrothendieckTopology M)
    (G : Pseudofunctor (Index L) (Index M)) (h : coverTest J T E D) (k : coverTest T S E G) :
    coverTest J S E (D.comp G) :=
  (coverIff J S E _).mpr (compatibleComp J T S E D ((coverIff J T E D).mp h)
    G ((coverIff T S E G).mp k))

variable (X Y : Extensions J E)

def liftedIso {a b : X ⟶ Y} (p : ((restriction J E).mapFunctor X Y).obj a ≅ ((restriction J E).mapFunctor X Y).obj b) : a ≅ b := by
  letI : ((restriction J E).mapFunctor X Y).IsEquivalence := restrictionLocal J E X Y
  exact ((restriction J E).mapFunctor X Y).preimageIso p

theorem liftedMap {a b : X ⟶ Y} (p : ((restriction J E).mapFunctor X Y).obj a ≅ ((restriction J E).mapFunctor X Y).obj b) :
    ((restriction J E).mapFunctor X Y).map (liftedIso J E X Y p).hom = p.hom := by
  letI : ((restriction J E).mapFunctor X Y).IsEquivalence := restrictionLocal J E X Y
  exact ((restriction J E).mapFunctor X Y).map_preimage p.hom

theorem liftTriangle {a b c : X ⟶ Y} (p : ((restriction J E).mapFunctor X Y).obj a ≅ ((restriction J E).mapFunctor X Y).obj b)
    (q : ((restriction J E).mapFunctor X Y).obj b ≅ ((restriction J E).mapFunctor X Y).obj c) (r : ((restriction J E).mapFunctor X Y).obj a ≅ ((restriction J E).mapFunctor X Y).obj c) (h : p.hom ≫ q.hom = r.hom) :
    (liftedIso J E X Y p).hom ≫ (liftedIso J E X Y q).hom = (liftedIso J E X Y r).hom := by
  letI : ((restriction J E).mapFunctor X Y).IsEquivalence := restrictionLocal J E X Y
  apply ((restriction J E).mapFunctor X Y).map_injective
  rw [Functor.map_comp,liftedMap,liftedMap,liftedMap,h]

theorem liftPentagon {a b c d e : X ⟶ Y} (p : ((restriction J E).mapFunctor X Y).obj a ≅ ((restriction J E).mapFunctor X Y).obj b)
    (q : ((restriction J E).mapFunctor X Y).obj b ≅ ((restriction J E).mapFunctor X Y).obj c) (r : ((restriction J E).mapFunctor X Y).obj c ≅ ((restriction J E).mapFunctor X Y).obj d)
    (s : ((restriction J E).mapFunctor X Y).obj a ≅ ((restriction J E).mapFunctor X Y).obj e) (t' : ((restriction J E).mapFunctor X Y).obj e ≅ ((restriction J E).mapFunctor X Y).obj d)
    (h : p.hom ≫ q.hom ≫ r.hom = s.hom ≫ t'.hom) :
    (liftedIso J E X Y p).hom ≫ (liftedIso J E X Y q).hom ≫ (liftedIso J E X Y r).hom =
      (liftedIso J E X Y s).hom ≫ (liftedIso J E X Y t').hom := by
  letI : ((restriction J E).mapFunctor X Y).IsEquivalence := restrictionLocal J E X Y
  apply ((restriction J E).mapFunctor X Y).map_injective
  simp only [Functor.map_comp,liftedMap]
  exact h
end Sites

section Fibres
variable {C : Type u} [Category.{v} C] {A B U V : C}
  (j : A ⟶ B) (p : A ⟶ U) (H : U ⟶ V)

def Fibre := { q : B ⟶ U // j ≫ q = p }

def pushFibre : Fibre j p → Fibre j (p ≫ H) :=
  fun q => ⟨q.val ≫ H,by rw [← Category.assoc,q.property]⟩

def retractFibre (G : V ⟶ U) (r : H ≫ G = 𝟙 U) : Fibre j (p ≫ H) → Fibre j p :=
  fun q => ⟨q.val ≫ G,by rw [← Category.assoc,q.property,Category.assoc,r,Category.comp_id]⟩

theorem recoverFibre (G : V ⟶ U) (r : H ≫ G = 𝟙 U) :
    Function.LeftInverse (retractFibre j p H G r) (pushFibre j p H) := by
  intro q
  apply Subtype.ext
  change (q.val ≫ H) ≫ G = q.val
  rw [Category.assoc,r,Category.comp_id]

theorem fibreCriterion :
    (∀ (A' B' : C) (i : A' ⟶ B') (b : A' ⟶ U),
      Nonempty (Fibre i (b ≫ H)) → Nonempty (Fibre i b)) ↔ ∃ G : V ⟶ U, H ≫ G = 𝟙 U := by
  constructor
  · intro k
    obtain ⟨q⟩ := k U V H (𝟙 U) ⟨𝟙 V,by simp⟩
    exact ⟨q.val,q.property⟩
  · rintro ⟨G,r⟩ _ _ i b ⟨q⟩
    exact ⟨retractFibre i b H G r q⟩

theorem fibreLoss : (¬ ∃ G : V ⟶ U, H ≫ G = 𝟙 U) ↔
    IsEmpty (Fibre H (𝟙 U)) ∧ Nonempty (Fibre H ((𝟙 U) ≫ H)) := by
  constructor
  · exact fun h => ⟨⟨fun q => h ⟨q.val,q.property⟩⟩,⟨𝟙 V,by simp⟩⟩
  · exact fun h ⟨G,r⟩ => h.1.false ⟨G,r⟩
end Fibres
end

#print axioms onRepresentatives
#print axioms representativeTest
#print axioms extensionTest
#print axioms coverTest
#print axioms coverIff
#print axioms siteComparison
#print axioms siteComposition
#print axioms liftedIso
#print axioms liftedMap
#print axioms liftTriangle
#print axioms liftPentagon
#print axioms Fibre
#print axioms pushFibre
#print axioms retractFibre
#print axioms recoverFibre
#print axioms fibreCriterion
#print axioms fibreLoss
end KUOS.Architecture.DependentOriginationEtaV144
