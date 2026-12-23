import KUOS.Architecture.DependentOriginationEtaV85
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Recovery of evaluated comparisons over localization equalities. Derivations remain distinct.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV86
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
open KUOS.Architecture.DependentOriginationEtaV84
open KUOS.Architecture.DependentOriginationEtaV85
open KUOS.DependentOriginationFreePathEvaluatorV2_57

variable {C : Type u} [Category.{u} C] (W V : MorphismProperty C)
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))
  (D : PointwiseWAdjointEquivalenceData (W := W) R)

def sameImage {X Y : LocalizationPaths W} (p q : X ⟶ Y) : Prop :=
  (Quotient.functor (Localization.Construction.relations W)).map p =
    (Quotient.functor (Localization.Construction.relations W)).map q

def Comparisons :=
  ∀ (X Y : LocalizationPaths W) (p q : X ⟶ Y), sameImage W p q →
    ((freePathEvaluator W R D).map p ≅ (freePathEvaluator W R D).map q)

def Agrees (H : Comparisons W R D) : Prop :=
  ∀ (X Y : LocalizationPaths W) (p q : X ⟶ Y)
    (c : GeneratedLocalization2Cell W p q) (e : sameImage W p q),
    generatedLocalization2CellEvaluationIso W R D c = H X Y p q e

/-- Local tests include both left and right contexts of a generating relation. -/
def LocalLaws (H : Comparisons W R D) : Prop :=
  (∀ (X Y : LocalizationPaths W) (p q : X ⟶ Y)
    (c : GeneratedCompClosure2Cell W p q) (e : sameImage W p q),
    generatedLocalization2CellEvaluationIso W R D (.ofCompClosure c) = H X Y p q e) ∧
  (∀ (X Y : LocalizationPaths W) (p : X ⟶ Y) (e : sameImage W p p),
    H X Y p p e = Iso.refl _) ∧
  (∀ (X Y : LocalizationPaths W) (p q : X ⟶ Y) (e : sameImage W p q) (d : sameImage W q p),
    H X Y q p d = (H X Y p q e).symm) ∧
  (∀ (X Y : LocalizationPaths W) (p q r : X ⟶ Y) (e : sameImage W p q)
    (d : sameImage W q r) (k : sameImage W p r), H X Y p r k = H X Y p q e ≪≫ H X Y q r d)

theorem localIff (H : Comparisons W R D) : LocalLaws W R D H ↔ Agrees W R D H := by
  constructor
  · rintro ⟨gen,idH,symH,compH⟩ X Y p q c
    induction c with
    | ofCompClosure c => exact gen _ _ _ _ c
    | refl p => exact fun e => (idH _ _ p e).symm
    | symm a ih =>
      intro e
      have d := generatedLocalization2Cell_equalInLocalization W a
      rw [generatedLocalization2CellEvaluationIso_symm, ih d, symH _ _ _ _ d e]
    | trans a b ia ib =>
      intro e
      have d := generatedLocalization2Cell_equalInLocalization W a
      have k := generatedLocalization2Cell_equalInLocalization W b
      rw [generatedLocalization2CellEvaluationIso_trans, ia d, ib k, compH _ _ _ _ _ d k e]
  · intro h
    refine ⟨fun X Y p q c => h X Y p q (.ofCompClosure c), ?_, ?_, ?_⟩
    · intro X Y p e
      exact (h X Y p p (.refl p) e).symm
    · intro X Y p q e d
      obtain ⟨a⟩ := nonempty_generatedLocalization2Cell_of_equalInLocalization W e
      rw [← h X Y q p (.symm a) d, ← h X Y p q a e]
      rfl
    · intro X Y p q r e d k
      obtain ⟨a⟩ := nonempty_generatedLocalization2Cell_of_equalInLocalization W e
      obtain ⟨b⟩ := nonempty_generatedLocalization2Cell_of_equalInLocalization W d
      rw [← h X Y p r (.trans a b) k, ← h X Y p q a e, ← h X Y q r b d]
      rfl

def Recoverable : Prop := ∃! H : Comparisons W R D, LocalLaws W R D H

theorem recoveryIff : Recoverable W R D ↔ GeneratedHolonomyTrivial W R D := by
  constructor
  · rintro ⟨H,h,_⟩
    have a := (localIff W R D H).mp h
    apply generatedHolonomyTrivial_of_evaluationPathIndependent
    intro X Y p q c d
    have e := generatedLocalization2Cell_equalInLocalization W c
    exact (a X Y p q c e).trans (a X Y p q d e).symm
  · intro h
    let H : Comparisons W R D := fun _ _ _ _ e => chosenGeneratedEvaluationIsoOfEquality W R D e
    have a : Agrees W R D H := fun _ _ _ _ c e =>
      generatedLocalization2CellEvaluationIso_eq_chosen_of_holonomyTrivial W R D h e c
    refine ⟨H,(localIff W R D H).mpr a,?_⟩
    intro K k
    funext X Y p q e
    obtain ⟨c⟩ := nonempty_generatedLocalization2Cell_of_equalInLocalization W e
    exact ((localIff W R D K).mp k X Y p q c e).symm.trans (a X Y p q c e)

theorem factorRecoveryIff : Recoverable W R D ↔ factors W R :=
  (recoveryIff W R D).trans (factorizationIffFlat W R D).symm

theorem recoveryFailure : ¬ Recoverable W R D ↔
    ∃ (X Y : LocalizationPaths W) (p : X ⟶ Y) (c : GeneratedLocalizationLoop W p),
      generatedHolonomy W R D c ≠ Iso.refl _ :=
  (not_congr (factorRecoveryIff W R D)).trans (nonfactorizationIffWitness W R D)

theorem indistinguishable {X Y : LocalizationPaths W} {p q : X ⟶ Y}
    (a b : GeneratedLocalization2Cell W p q) :
    generatedLocalization2CellEvaluationIso W R D a =
      generatedLocalization2CellEvaluationIso W R D b ↔
    generatedHolonomy W R D (generatedLocalization2CellDifference W a b) = Iso.refl _ :=
  generatedLocalization2CellEvaluationIso_eq_iff_differenceHolonomy_trivial W R D a b

theorem noSyntaxRecovery {X Y : LocalizationPaths W} (p : X ⟶ Y) :
    ¬ Function.Injective (fun c : GeneratedLocalization2Cell W p p =>
      generatedLocalization2CellEvaluationIso W R D c) := by
  intro hinj
  have bad : (GeneratedLocalization2Cell.refl p : GeneratedLocalization2Cell W p p) =
      GeneratedLocalization2Cell.symm (.refl p) := hinj (by apply Iso.ext; rfl)
  cases bad

def Supports : Prop := ∃ d : PointwiseWAdjointEquivalenceData (W := W) R, Recoverable W R d

theorem supportsIff : Supports W R ↔ factors W R := by
  constructor
  · rintro ⟨d,h⟩
    exact (factorRecoveryIff W R d).mp h
  · intro h
    obtain ⟨a,k⟩ := (factorizationCriterion W R).mp h
    exact ⟨pointwiseWAdjointEquivalenceDataOfAdmissible W a, (recoveryIff W R _).mpr k⟩

theorem transferOrderIff :
    (∀ Z, Supports W Z → Supports V Z) ↔ localizedMarks V ≤ localizedMarks W := by
  simp only [supportsIff]
  exact factorOrderIff V W

theorem transferIff :
    (∀ Z, Supports W Z ↔ Supports V Z) ↔ localizedMarks W = localizedMarks V := by
  simp only [supportsIff]
  exact factorImageIff W V

theorem transferChosen (E : PointwiseWAdjointEquivalenceData (W := V) R)
    (h : localizedMarks W = localizedMarks V) :
    Recoverable W R D ↔ Recoverable V R E :=
  (recoveryIff W R D).trans ((flatTransfer W V h R D E).trans (recoveryIff V R E).symm)

variable (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))

def Compatible : Prop := Supports W R ∧
  ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) → IsEmpty (R.obj ⟨x⟩)

theorem compatibleIff : Compatible W R J ↔ rawAdmissible W J R := by
  constructor
  · rintro ⟨s,b⟩
    obtain ⟨P⟩ := (supportsIff W R).mp s
    exact ⟨(boundaryEmpty W J R).mpr b,P,catWeights P.lift⟩
  · intro h
    exact ⟨(supportsIff W R).mpr (rawFactor W J R h), (boundaryEmpty W J R).mp h.1⟩

theorem compatibleTransfer (h : V ≤ localizedMarks W) :
    (∀ Z, Compatible W Z J → Compatible V Z K) ↔ boundaryIncludes W V J K := by
  simp only [compatibleIff]
  exact admissibleTransfer W V J K h

theorem jointPreservation :
    ((∀ Z, Supports W Z ↔ Supports V Z) ∧ (∀ Z, Compatible W Z J ↔ Compatible V Z K)) ↔
    (localizedMarks W = localizedMarks V ∧ ∀ x : C,
      (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) ↔ (⊥ : Sieve (V.Q.obj x)) ∈ K (V.Q.obj x)) := by
  simp only [transferIff, compatibleIff]
  exact ⟨fun h => ⟨h.1,(admissibleIffProfile W V J K h.1).mp h.2⟩,
    fun h => ⟨h.1,(admissibleIffProfile W V J K h.1).mpr h.2⟩⟩

theorem etaRecovery (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (A : RefinementAtlas.{u,u,w} (LocalizedContext W)) :
    extendsAtlas W hi A R ↔ boundaryCondition W A R ∧ Recoverable W R D :=
  (imageFlat W hi A R D).trans (and_congr Iff.rfl (recoveryIff W R D).symm)

open Kuu.F112.Physical
theorem physicalRecoveryH (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (E : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) :
    extendsAtlas physicalMarks physicalIso localizedFaceAtlas S ↔ Recoverable physicalMarks S E :=
  (KUOS.Architecture.DependentOriginationEtaV83.physicalExtensionImage S E).trans
    ((physicalKernelCriterion S E).symm.trans (factorRecoveryIff physicalMarks S E).symm)

end
#print axioms sameImage
#print axioms Comparisons
#print axioms Agrees
#print axioms LocalLaws
#print axioms localIff
#print axioms Recoverable
#print axioms recoveryIff
#print axioms factorRecoveryIff
#print axioms recoveryFailure
#print axioms indistinguishable
#print axioms noSyntaxRecovery
#print axioms Supports
#print axioms supportsIff
#print axioms transferOrderIff
#print axioms transferIff
#print axioms transferChosen
#print axioms Compatible
#print axioms compatibleIff
#print axioms compatibleTransfer
#print axioms jointPreservation
#print axioms etaRecovery
#print axioms physicalRecoveryH
end KUOS.Architecture.DependentOriginationEtaV86
