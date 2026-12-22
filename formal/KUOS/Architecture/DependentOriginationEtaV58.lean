import KUOS.Architecture.DependentOriginationEtaV57

/-! Raw contextual systems and admissible Cat-valued generators on the localization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV58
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

def rawBoundary : Prop :=
  ∀ Y : Cat.{u,u}, ∀ x : C, (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) →
    Nonempty ((R.obj ⟨x⟩ ⟶ Y) ≌ Discrete Unit)

def weightedLift : Prop :=
  ∃ P : HigherLocalizationFactorization (W := W) R, HasWeights P.lift

def rawAdmissible : Prop := rawBoundary W J R ∧ weightedLift W R

theorem rawFactor (h : rawAdmissible W J R) :
    HasHigherLocalizationFactorization (W := W) R := by
  obtain ⟨P, _⟩ := h.2
  exact ⟨P⟩

theorem rawFlat (D : PointwiseWAdjointEquivalenceData (W := W) R)
    (h : rawAdmissible W J R) : GeneratedHolonomyTrivial W R D :=
  (factorizationIffFlat W R D).mp (rawFactor W J R h)

theorem rawFlatIff (D : PointwiseWAdjointEquivalenceData (W := W) R)
    (hw : ∀ P : HigherLocalizationFactorization (W := W) R, HasWeights P.lift) :
    rawAdmissible W J R ↔ rawBoundary W J R ∧ GeneratedHolonomyTrivial W R D := by
  refine ⟨fun h => ⟨h.1, rawFlat W J R D h⟩, ?_⟩
  rintro ⟨b, h⟩
  obtain ⟨P⟩ := (factorizationIffFlat W R D).mpr h
  exact ⟨b, P, hw P⟩

variable (F G : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u})

include hi in
theorem boundaryIff :
    admissible F J ↔ rawBoundary W J (restrictHigherLocalizedSystem W F) := by
  constructor
  · intro h Y x hx
    exact (groupoidStackTest _ J hi).mp (h Y) (W.Q.obj x) hx
  · intro h Y
    apply (groupoidStackTest _ J hi).mpr
    intro z hz
    obtain ⟨x, hx⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op z))
    have e : W.Q.obj x = z := congrArg (fun t => t.unop.unop) hx
    subst z
    exact h Y x hz

theorem boundaryTransport (S : RawHigherContextualSystem.{u,u,u,u} (Context := C))
    (e : Bicategory.Equivalence R S) : rawBoundary W J R ↔ rawBoundary W J S := by
  unfold rawBoundary
  apply forall_congr'
  intro Y
  apply forall_congr'
  intro x
  apply forall_congr'
  intro _
  let k := densityPre (atObject e ⟨x⟩) Y
  exact ⟨fun ⟨i⟩ => ⟨k.trans i⟩, fun ⟨i⟩ => ⟨k.symm.trans i⟩⟩

def liftComparison (P : HigherLocalizationFactorization (W := W) R) :
    Bicategory.Equivalence (restrictHigherLocalizedSystem W P.lift) R :=
  promote P.comparison (fun x => P.comparison_isEquivalence x.as)

include hi in
theorem anyLiftIff (P : HigherLocalizationFactorization (W := W) R) :
    admissible P.lift J ↔ rawBoundary W J R :=
  (boundaryIff W J hi P.lift).trans
    (boundaryTransport W J _ R (liftComparison W R P))

include hi in
theorem rawImageIff :
    rawAdmissible W J R ↔ ∃ P : HigherLocalizationFactorization (W := W) R,
      admissible P.lift J ∧ HasWeights P.lift := by
  constructor
  · rintro ⟨b, P, hw⟩
    exact ⟨P, (anyLiftIff W J hi R P).mpr b, hw⟩
  · rintro ⟨P, ha, hw⟩
    exact ⟨(anyLiftIff W J hi R P).mp ha, P, hw⟩

theorem presentationLocal :
    (higherLocalizedRestrictionHomFunctor (W := W) F G).IsEquivalence where
  faithful := higherLocalizedRestrictionHomFunctor_faithful (W := W) F G
  full := higherLocalizedRestrictionHomFunctor_full (W := W) F G
  essSurj := higherLocalizedRestrictionHomFunctor_essSurj_of_extensionExists (W := W) F G
    (higherLocalizedCanonicalStrongTransExtensionExists (W := W) F G)

variable (X Y : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val))) (Z : (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)))

def rawObject : (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)) :=
  ⟨restrictHigherLocalizedSystem W X.val, (boundaryIff W J hi X.val).mp X.property.1,
    ⟨X.val, 𝟙 _, fun x => show (𝟭 (X.val.obj ⟨op (op (W.Q.obj x))⟩)).IsEquivalence by infer_instance⟩,
    X.property.2⟩

def rawHom : (X ⟶ Y) ⥤ (rawObject W J hi X ⟶ rawObject W J hi Y) where
  obj f := InducedBicategory.mkHom ((higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).obj f.hom)
  map m := ⟨(higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem rawLocal : (rawHom W J hi X Y).IsEquivalence := by
  let L := forgetHom (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) X Y
  let N := forgetHom (rawAdmissible W J) (rawObject W J hi X) (rawObject W J hi Y)
  letI := L.isEquivalence_functor
  letI := N.isEquivalence_functor
  letI := presentationLocal W X.val Y.val
  letI : (rawHom W J hi X Y ⋙ N.functor).IsEquivalence :=
    (inferInstance : (L.functor ⋙ higherLocalizedRestrictionHomFunctor (W := W) X.val Y.val).IsEquivalence)
  exact Functor.isEquivalence_of_comp_right (rawHom W J hi X Y) N.functor

def rawRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val)) (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)) where
  obj X := rawObject W J hi X
  map {X Y} := (rawHom W J hi X Y).obj
  map₂ {X Y} := (rawHom W J hi X Y).map
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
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

theorem rawEssential :
    ∃ T : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val)), Nonempty (Bicategory.Equivalence ((rawRestriction W J hi).obj T) Z) := by
  obtain ⟨P, ha, hw⟩ := (rawImageIff W J hi Z.val).mp Z.property
  refine ⟨⟨P.lift, ha, hw⟩, ⟨?_⟩⟩
  apply liftEquivalence (rawAdmissible W J)
  exact liftComparison W Z.val P

theorem rawCriterion : LocalAndEssential (rawRestriction W J hi) :=
  ⟨rawLocal W J hi, rawEssential W J hi⟩

def rawWhitehead : WhiteheadBiequivalenceData (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => admissible F J ∧ HasWeights F) => x.val)) (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)) :=
  whiteheadOfCriterion (rawRestriction W J hi) (rawCriterion W J hi)

theorem rawForward : (rawWhitehead W J hi).forward =
    rawRestriction W J hi := rfl

def rawReverse := reversePseudo (rawWhitehead W J hi)
def rawCoherent := coherent (rawWhitehead W J hi)
def rawUnit := unitEquivalence (rawWhitehead W J hi)
def rawCounitEquiv := counitEquivalence (rawWhitehead W J hi)

theorem rawUniversal :
    LocalAndEssential (rawRestriction W J hi) ∧
    LocalAndEssential (rawReverse W J hi) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (rawRestriction W J hi) (rawReverse W J hi)),
      i.hom = (rawCoherent W J hi).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (rawReverse W J hi) (rawRestriction W J hi))
        (Pseudofunctor.id _),
      j.hom = (rawCoherent W J hi).datum.base.counit) ∧
    ForwardSwallowtailPredicate (rawCoherent W J hi).datum
      (rawCoherent W J hi).forwardInterchanger ∧
    ReverseSwallowtailPredicate (rawCoherent W J hi).datum
      (rawCoherent W J hi).reverseInterchanger := by
  let E := rawWhitehead W J hi
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩


def stackToRaw := (stackRestriction J hi Cat.{u,u}).comp (rawRestriction W J hi)

theorem stackToRawCriterion : LocalAndEssential (stackToRaw W J hi) :=
  compositeCriterion _ _ (restrictionUniversal J hi Cat.{u,u}).1 (rawUniversal W J hi).1

def stackRawWhitehead := whiteheadOfCriterion (stackToRaw W J hi) (stackToRawCriterion W J hi)
def stackRawCoherent := coherent (stackRawWhitehead W J hi)

open Kuu.F112.Physical
theorem physicalBoundaryIff (T : GrothendieckTopology (LocalizedContext physicalMarks))
    (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S)
    (hw : ∀ P : HigherLocalizationFactorization (W := physicalMarks) S, HasWeights P.lift) :
    rawAdmissible physicalMarks T S ↔ rawBoundary physicalMarks T S ∧ physicalCondition S D := by
  rw [rawFlatIff physicalMarks T S D hw, ← factorizationIffFlat physicalMarks S D]
  exact and_congr_right fun _ => physicalKernelCriterion S D

end
#print axioms rawBoundary
#print axioms weightedLift
#print axioms rawAdmissible
#print axioms rawFactor
#print axioms rawFlat
#print axioms rawFlatIff
#print axioms boundaryIff
#print axioms boundaryTransport
#print axioms liftComparison
#print axioms anyLiftIff
#print axioms rawImageIff
#print axioms presentationLocal
#print axioms rawObject
#print axioms rawHom
#print axioms rawLocal
#print axioms rawRestriction
#print axioms rawEssential
#print axioms rawCriterion
#print axioms rawWhitehead
#print axioms rawForward
#print axioms rawReverse
#print axioms rawCoherent
#print axioms rawUnit
#print axioms rawCounitEquiv
#print axioms rawUniversal
#print axioms stackToRaw
#print axioms stackToRawCriterion
#print axioms stackRawWhitehead
#print axioms stackRawCoherent
#print axioms physicalBoundaryIff
end KUOS.Architecture.DependentOriginationEtaV58
