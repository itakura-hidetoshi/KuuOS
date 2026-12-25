import KUOS.Architecture.DependentOriginationEtaV127
import KUOS.Architecture.DependentOriginationEtaV66

/-! Admissibility alone for directed sites with stack and Cat targets.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV141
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

section Directed
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (E : Type w) [Bicategory.{u,u} E]

abbrev WithWeights := InducedBicategory _ (fun x : Subtype
  (fun D : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible D J ∧ HasWeights D) => x.val)

abbrev AdmissibleOnly := InducedBicategory _ (fun x : Subtype
  (fun D : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible D J) => x.val)

abbrev Extensions := InducedBicategory _ (fun x : Subtype
  (fun R : Pseudofunctor (StackObjects J) E => NativeCocont R) => x.val)

def forgetWeights : Pseudofunctor (WithWeights J E) (AdmissibleOnly J E) where
  obj A := ⟨A.val,A.property.1⟩
  map p := InducedBicategory.mkHom p.hom
  map₂ m := ⟨m.hom⟩
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    erw [Category.comp_id]
    rfl
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    erw [Category.comp_id]
    rfl
  map₂_associator _ _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Bicategory.id_whiskerRight, Category.id_comp]
    erw [Bicategory.whiskerLeft_id, Category.id_comp, Category.comp_id]
    rfl
  map₂_left_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.id_whiskerRight, Category.id_comp]
    rfl
  map₂_right_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.whiskerLeft_id, Category.id_comp]
    rfl



def restriction : Pseudofunctor (Extensions J E) (AdmissibleOnly J E) :=
  (stackGen J (constructed J) E).comp (forgetWeights J E)

theorem forgetLocal (A B : WithWeights J E) :
    ((forgetWeights J E).mapFunctor A B).IsEquivalence := by
    let H := (forgetWeights J E).mapFunctor A B
    let ff : H.FullyFaithful :=
      { preimage := fun m => ⟨m.hom⟩
        map_preimage := fun _ => rfl
        preimage_map := fun _ => rfl }
    letI := ff.full
    letI := ff.faithful
    letI : H.EssSurj := ⟨fun p => ⟨InducedBicategory.mkHom p.hom,⟨Iso.refl _⟩⟩⟩
    exact (show H.IsEquivalence from {})

theorem restrictionLocal (A B : Extensions J E) :
    ((restriction J E).mapFunctor A B).IsEquivalence := by
  let F := stackGen J (constructed J) E
  letI := (stackCriterionD J (constructed J) E).1 A B
  letI := forgetLocal J E (F.obj A) (F.obj B)
  exact (inferInstance : (F.mapFunctor A B ⋙ (forgetWeights J E).mapFunctor
    (F.obj A) (F.obj B)).IsEquivalence)

def homComparison (A B : Extensions J E) :
    CategoryTheory.Equivalence (A ⟶ B) ((restriction J E).obj A ⟶ (restriction J E).obj B) := by
  letI := restrictionLocal J E A B
  exact ((restriction J E).mapFunctor A B).asEquivalence

theorem uniqueModification {A B : Extensions J E} {p q : A ⟶ B}
    (m : (restriction J E).map p ⟶ (restriction J E).map q) :
    ∃! n : p ⟶ q, (restriction J E).map₂ n = m := by
  let H := (restriction J E).mapFunctor A B
  letI : H.IsEquivalence := restrictionLocal J E A B
  change ∃! n : p ⟶ q, H.map n = m
  exact ⟨H.preimage m, H.map_preimage m, fun n h => H.map_injective (h.trans (H.map_preimage m).symm)⟩

variable (hw : ∀ Z : AdmissibleOnly J E, HasWeights Z.val)
  (Z : AdmissibleOnly J E)

def equipped : WithWeights J E := ⟨Z.val,Z.property,hw Z⟩

def extendContext : Extensions J E := rebuild J E (equipped J E hw Z)

def recoverContext :
    Bicategory.Equivalence ((restriction J E).obj (extendContext J E hw Z)) Z :=
  carry (forgetWeights J E)
    (chain (carry (admRestriction J E) (recoverPull J (constructed J) E (equipped J E hw Z)))
      (admLift J E (equipped J E hw Z)))

include hw in
theorem universalCriterion : LocalAndEssential (restriction J E) :=
  ⟨restrictionLocal J E,fun T => ⟨extendContext J E hw T,⟨recoverContext J E hw T⟩⟩⟩

def presentation := whiteheadOfCriterion (restriction J E) (universalCriterion J E hw)
def inverseRestriction := reversePseudo (presentation J E hw)
def comparisonData := coherent (presentation J E hw)

theorem coherentUniversal :
    LocalAndEssential (restriction J E) ∧
    LocalAndEssential (inverseRestriction J E hw) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (restriction J E) (inverseRestriction J E hw)),
      i.hom = (comparisonData J E hw).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (inverseRestriction J E hw) (restriction J E))
        (Pseudofunctor.id _),
      j.hom = (comparisonData J E hw).datum.base.counit) ∧
    ForwardSwallowtailPredicate (comparisonData J E hw).datum
      (comparisonData J E hw).forwardInterchanger ∧
    ReverseSwallowtailPredicate (comparisonData J E hw).datum
      (comparisonData J E hw).reverseInterchanger := by
  let E := presentation J E hw
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩



variable {L : Type u} [Category.{u} L] (T : GrothendieckTopology L)

def stackPresentation := presentation J (StackObjects T) (fun X => allStackWeights T X.val)
def stackComparison := coherent (stackPresentation J T)

theorem stackUniversal :
    LocalAndEssential (restriction J (StackObjects T)) ∧
    LocalAndEssential (reversePseudo (stackPresentation J T)) :=
  ⟨criterionOfWhitehead (stackPresentation J T), reverseCriterion (stackPresentation J T)⟩

def stackExtension := extendContext J (StackObjects T) (fun X => allStackWeights T X.val)
def stackRecovery (X : AdmissibleOnly J (StackObjects T)) :
    Bicategory.Equivalence ((restriction J (StackObjects T)).obj (stackExtension J T X)) X :=
  recoverContext J (StackObjects T) (fun Y => allStackWeights T Y.val) X

def catPresentation := presentation J Cat.{u,u} (fun X => catWeights X.val)
theorem catUniversal : LocalAndEssential (restriction J Cat.{u,u}) :=
  criterionOfWhitehead (catPresentation J)
end Directed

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



def rawAdmissible : Prop := ∃ P : HigherLocalizationFactorization (W := W) R,
  admissible P.lift J

theorem rawIff : rawDirected W J R ↔ rawAdmissible W J R := by
  constructor
  · rintro ⟨P,h,_⟩
    exact ⟨P,h⟩
  · rintro ⟨P,h⟩
    exact ⟨P,h,catWeights P.lift⟩

theorem rawEssential (h : rawAdmissible W J R) :
    ∃ F : Extensions J Cat.{u,u}, Nonempty (Bicategory.Equivalence
      ((stackToRaw W J (constructed J)).obj F) ⟨R,(rawIff W J R).mpr h⟩) :=
  (stackToRawCriterion W J (constructed J)).2 ⟨R,(rawIff W J R).mpr h⟩
end Raw
end

#print axioms WithWeights
#print axioms AdmissibleOnly
#print axioms Extensions
#print axioms forgetWeights
#print axioms restriction
#print axioms forgetLocal
#print axioms restrictionLocal
#print axioms homComparison
#print axioms uniqueModification
#print axioms equipped
#print axioms extendContext
#print axioms recoverContext
#print axioms universalCriterion
#print axioms presentation
#print axioms inverseRestriction
#print axioms comparisonData
#print axioms coherentUniversal
#print axioms stackPresentation
#print axioms stackComparison
#print axioms stackUniversal
#print axioms stackExtension
#print axioms stackRecovery
#print axioms catPresentation
#print axioms catUniversal
#print axioms rawAdmissible
#print axioms rawIff
#print axioms rawEssential
end KUOS.Architecture.DependentOriginationEtaV141
