import KUOS.Architecture.DependentOriginationEtaV27
import KUOS.DependentOriginationExactHigherAdmissibleV4_50

/-! Restriction along η with the original DO₂ admissibility predicate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV28
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV20
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactHigherAdmissibleV4_50
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u w

section Independent
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

/-- The Whitehead data are transported only along an equivalence of
membership predicates. No arrows or higher witnesses are quotiented. -/
def withMembership
    (S : RawHigherContextualSystem.{u,u,u,u} (Context := C) → Prop)
    (e : ∀ T, HasHigherLocalizationFactorization (W := W) T ↔ S T) :
    WhiteheadBiequivalenceData
      (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val))
      (InducedBicategory _ (fun x : Subtype S => x.val)) := by
  have eq : (fun T => HasHigherLocalizationFactorization (W := W) T) = S :=
    funext (fun T => propext (e T))
  subst S
  exact etaWhiteheadBiequivalence W A hi hn

/-- Forgetting the membership proof preserves the entire pseudofunctor,
including its action on noninvertible cells and both comparisons. -/
theorem withMembership_forget
    (S : RawHigherContextualSystem.{u,u,u,u} (Context := C) → Prop)
    (e : ∀ T, HasHigherLocalizationFactorization (W := W) T ↔ S T) :
    (withMembership W A hi hn S e).forward.comp
      (InducedBicategory.forget (F := fun x : Subtype S => x.val)).toPseudofunctor =
    (etaRestriction W A hi hn).comp (InducedBicategory.forget (F := fun x : Subtype
      (fun T : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
        HasHigherLocalizationFactorization (W := W) T) => x.val)).toPseudofunctor := by
  have eq : (fun T => HasHigherLocalizationFactorization (W := W) T) = S :=
    funext (fun T => propext (e T))
  subst S
  rfl

theorem presentationIffExtension :
    HasExactHigherDependentOriginationPresentation (W := W) A R ↔
      CocontinuousExtension W A hi hn R :=
  (exactOnGroupoid W A hi hn R).trans (essentialImage W A hi hn R).symm

include hi hn in
/-- Weak admissibility supplies an actual choice. Only the evaluation of
generated loops is tested. -/
theorem presentationIffAllChoices :
    HasExactHigherDependentOriginationPresentation (W := W) A R ↔
      IsHigherWAdmissible W R ∧
        ∀ D : PointwiseWAdjointEquivalenceData (W := W) R, GeneratedHolonomyTrivial W R D := by
  rw [exactOnGroupoid W A hi hn R]
  constructor
  · intro h
    obtain ⟨a, _⟩ := (factorizationCriterion W R).mp h
    exact ⟨a, fun D => (factorizationIffFlat W R D).mp h⟩
  · rintro ⟨a, h⟩
    exact (factorizationCriterion W R).mpr ⟨a, h _⟩

include hi hn in
theorem presentationIffOneChoice :
    HasExactHigherDependentOriginationPresentation (W := W) A R ↔
      ∃ D : PointwiseWAdjointEquivalenceData (W := W) R, GeneratedHolonomyTrivial W R D := by
  rw [exactOnGroupoid W A hi hn R]
  constructor
  · intro h
    obtain ⟨a, k⟩ := (factorizationCriterion W R).mp h
    exact ⟨pointwiseWAdjointEquivalenceDataOfAdmissible W a, k⟩
  · rintro ⟨D, k⟩
    exact (factorizationIffFlat W R D).mpr k

def presentationWhitehead :
    WhiteheadBiequivalenceData
      (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val))
      (InducedBicategory _ (fun x : Subtype
        (fun T : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
          HasExactHigherDependentOriginationPresentation (W := W) A T) => x.val)) :=
  withMembership W A hi hn (HasExactHigherDependentOriginationPresentation (W := W) A)
    (fun T => (exactOnGroupoid W A hi hn T).symm)

def presentationRestriction := (presentationWhitehead W A hi hn).forward
def presentationReverse := reversePseudo (presentationWhitehead W A hi hn)

theorem presentationRestriction_forget :
    (presentationRestriction W A hi hn).comp
      (InducedBicategory.forget (F := fun x : Subtype
        (fun T : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
          HasExactHigherDependentOriginationPresentation (W := W) A T) => x.val)).toPseudofunctor =
    (etaRestriction W A hi hn).comp (InducedBicategory.forget (F := fun x : Subtype
      (fun T : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
        HasHigherLocalizationFactorization (W := W) T) => x.val)).toPseudofunctor :=
  withMembership_forget W A hi hn (HasExactHigherDependentOriginationPresentation (W := W) A)
    (fun T => (exactOnGroupoid W A hi hn T).symm)

theorem presentationRestriction_obj
    (X : InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val)) :
    ((presentationRestriction W A hi hn).obj X).val = (eta W A hi hn).comp X.val :=
  congrArg (fun F : Pseudofunctor
      (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val))
      (RawHigherContextualSystem.{u,u,u,u} (Context := C)) => F.obj X) (presentationRestriction_forget W A hi hn)

def presentationCoherent := coherent (presentationWhitehead W A hi hn)
def presentationUnit := unitEquivalence (presentationWhitehead W A hi hn)
def presentationCounit := counitEquivalence (presentationWhitehead W A hi hn)

theorem presentationUniversal :
    LocalAndEssential (presentationRestriction W A hi hn) ∧
    LocalAndEssential (presentationReverse W A hi hn) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (presentationRestriction W A hi hn) (presentationReverse W A hi hn)),
      i.hom = (presentationCoherent W A hi hn).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (presentationReverse W A hi hn) (presentationRestriction W A hi hn))
        (Pseudofunctor.id _),
      j.hom = (presentationCoherent W A hi hn).datum.base.counit) ∧
    ForwardSwallowtailPredicate (presentationCoherent W A hi hn).datum
      (presentationCoherent W A hi hn).forwardInterchanger ∧
    ReverseSwallowtailPredicate (presentationCoherent W A hi hn).datum
      (presentationCoherent W A hi hn).reverseInterchanger := by
  let E := presentationWhitehead W A hi hn
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end Independent

/- The v4.50 named realization uses the same universe for chart indices
and the objects of the value categories in this application. -/
section General
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,u} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

/-- Relate the two v4.50 interfaces via the original stack lift. -/
theorem admissibleIffPresentation :
    IsHigherDependentOriginationAdmissible (W := W) A R ↔
      HasExactHigherDependentOriginationPresentation (W := W) A R :=
  (isHigherDependentOriginationAdmissible_iff_stackFactorization (W := W) A R).trans
    (hasExactHigherDependentOriginationPresentation_iff_stackFactorization (W := W) A R).symm

include hi hn in
theorem admissibleIffFactorization :
    IsHigherDependentOriginationAdmissible (W := W) A R ↔
      HasHigherLocalizationFactorization (W := W) R :=
  (admissibleIffPresentation W A R).trans (exactOnGroupoid W A hi hn R)

theorem admissibleIffExtension :
    IsHigherDependentOriginationAdmissible (W := W) A R ↔
      CocontinuousExtension W A hi hn R :=
  (admissibleIffFactorization W A hi hn R).trans (essentialImage W A hi hn R).symm

include hi hn in
/-- Weak admissibility supplies an actual choice. Only the evaluation of
generated loops is tested. -/
theorem admissibleIffAllChoices :
    IsHigherDependentOriginationAdmissible (W := W) A R ↔
      IsHigherWAdmissible W R ∧
        ∀ D : PointwiseWAdjointEquivalenceData (W := W) R, GeneratedHolonomyTrivial W R D :=
  (admissibleIffPresentation W A R).trans (presentationIffAllChoices W A hi hn R)

include hi hn in
theorem admissibleIffOneChoice :
    IsHigherDependentOriginationAdmissible (W := W) A R ↔
      ∃ D : PointwiseWAdjointEquivalenceData (W := W) R, GeneratedHolonomyTrivial W R D :=
  (admissibleIffPresentation W A R).trans (presentationIffOneChoice W A hi hn R)

theorem admissibleIffNerve :
    IsHigherDependentOriginationAdmissible (W := W) A R ↔
      RepresentedByNerve W A (groupoidDescent W A hi hn) R :=
  (admissibleIffPresentation W A R).trans (representedIffExact W A _ R).symm

def admissibleWhitehead :
    WhiteheadBiequivalenceData
      (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val))
      (InducedBicategory _ (fun x : Subtype
        (fun T : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
          IsHigherDependentOriginationAdmissible (W := W) A T) => x.val)) :=
  withMembership W A hi hn (IsHigherDependentOriginationAdmissible (W := W) A)
    (fun T => (admissibleIffFactorization W A hi hn T).symm)

def admissibleRestriction := (admissibleWhitehead W A hi hn).forward
def admissibleReverse := reversePseudo (admissibleWhitehead W A hi hn)

theorem admissibleRestriction_forget :
    (admissibleRestriction W A hi hn).comp
      (InducedBicategory.forget (F := fun x : Subtype
        (fun T : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
          IsHigherDependentOriginationAdmissible (W := W) A T) => x.val)).toPseudofunctor =
    (etaRestriction W A hi hn).comp (InducedBicategory.forget (F := fun x : Subtype
      (fun T : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
        HasHigherLocalizationFactorization (W := W) T) => x.val)).toPseudofunctor :=
  withMembership_forget W A hi hn (IsHigherDependentOriginationAdmissible (W := W) A)
    (fun T => (admissibleIffFactorization W A hi hn T).symm)

theorem admissibleRestriction_obj
    (X : InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val)) :
    ((admissibleRestriction W A hi hn).obj X).val = (eta W A hi hn).comp X.val :=
  congrArg (fun F : Pseudofunctor
      (InducedBicategory _ (fun x : Subtype (PreservesAllInternal W A) => x.val))
      (RawHigherContextualSystem.{u,u,u,u} (Context := C)) => F.obj X) (admissibleRestriction_forget W A hi hn)

def admissibleCoherent := coherent (admissibleWhitehead W A hi hn)
def admissibleUnit := unitEquivalence (admissibleWhitehead W A hi hn)
def admissibleCounit := counitEquivalence (admissibleWhitehead W A hi hn)

theorem catUniversal :
    LocalAndEssential (admissibleRestriction W A hi hn) ∧
    LocalAndEssential (admissibleReverse W A hi hn) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (admissibleRestriction W A hi hn) (admissibleReverse W A hi hn)),
      i.hom = (admissibleCoherent W A hi hn).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (admissibleReverse W A hi hn) (admissibleRestriction W A hi hn))
        (Pseudofunctor.id _),
      j.hom = (admissibleCoherent W A hi hn).datum.base.counit) ∧
    ForwardSwallowtailPredicate (admissibleCoherent W A hi hn).datum
      (admissibleCoherent W A hi hn).forwardInterchanger ∧
    ReverseSwallowtailPredicate (admissibleCoherent W A hi hn).datum
      (admissibleCoherent W A hi hn).reverseInterchanger := by
  let E := admissibleWhitehead W A hi hn
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end General

section Obstruction
open KUOS.DependentOriginationFreePathEvaluatorV2_57
open KUOS.DependentOriginationQuotientRelationIsoExistenceV2_58

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,u} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))
  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))

include hi hn in
/-- Split failure of the weak test from a genuine nontrivial loop
when inverse data for the marked arrows can be supplied. -/
theorem obstruction :
    ¬ IsHigherDependentOriginationAdmissible (W := W) A R ↔
      (¬ IsHigherWAdmissible W R) ∨
      ∃ (D : PointwiseWAdjointEquivalenceData (W := W) R)
        (X Y : LocalizationPaths W) (p : X ⟶ Y) (γ : GeneratedLocalizationLoop W p),
          generatedHolonomy W R D γ ≠ Iso.refl _ := by
  rw [admissibleIffFactorization W A hi hn R]
  constructor
  · intro h
    by_cases a : IsHigherWAdmissible W R
    · let D := pointwiseWAdjointEquivalenceDataOfAdmissible W a
      exact Or.inr ⟨D, (nonfactorizationIffWitness W R D).mp h⟩
    · exact Or.inl a
  · rintro (h | ⟨D, k⟩)
    · intro t
      obtain ⟨a, _⟩ := (factorizationCriterion W R).mp t
      exact h a
    · exact (nonfactorizationIffWitness W R D).mpr k

open KUOS.DependentOriginationGeneratedHolonomyCountermodelV2_69

theorem weakBoundary
    (B : RefinementAtlas (LocalizedContext allMorphisms))
    (D : PointwiseWAdjointEquivalenceData (W := allMorphisms) counterSystem) :
    IsHigherWAdmissible allMorphisms counterSystem ∧
    (¬ IsHigherDependentOriginationAdmissible (W := allMorphisms) B counterSystem) ∧
    ∃ (X Y : LocalizationPaths allMorphisms) (p : X ⟶ Y)
      (γ : GeneratedLocalizationLoop allMorphisms p),
        generatedHolonomy allMorphisms counterSystem D γ ≠ Iso.refl _ := by
  obtain ⟨a, b⟩ := counterSystem_weaklyAdmissible_but_not_exactHigherDependentOrigination B
  exact ⟨a, b, octahedralWitness D⟩

end Obstruction

section Physical
open Kuu.F112.Physical

def physicalAdmissibleWhitehead :=
  admissibleWhitehead physicalMarks localizedFaceAtlas physicalIso physicalNonempty

def physicalAdmissibleCoherent := coherent physicalAdmissibleWhitehead
def physicalAdmissibleUnit := unitEquivalence physicalAdmissibleWhitehead
def physicalAdmissibleCounit := counitEquivalence physicalAdmissibleWhitehead

theorem physicalAdmissibleLegs :
    physicalAdmissibleUnit.hom = physicalAdmissibleCoherent.datum.base.unit ∧
    physicalAdmissibleCounit.hom = physicalAdmissibleCoherent.datum.base.counit :=
  ⟨rfl, rfl⟩

variable (R : RawHigherContextualSystem.{0,0,0,0} (Context := Site))

theorem physicalAdmissibleIff :
    IsHigherDependentOriginationAdmissible (W := physicalMarks) localizedFaceAtlas R ↔
      IsHigherWAdmissible physicalMarks R ∧
      ∀ D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R, physicalCondition R D := by
  rw [admissibleIffFactorization physicalMarks localizedFaceAtlas physicalIso physicalNonempty R]
  constructor
  · intro h
    obtain ⟨a, _⟩ := (factorizationCriterion physicalMarks R).mp h
    exact ⟨a, fun D => (physicalKernelCriterion R D).mp h⟩
  · rintro ⟨a, h⟩
    let D := pointwiseWAdjointEquivalenceDataOfAdmissible physicalMarks a
    exact (physicalKernelCriterion R D).mpr (h D)

theorem physicalAdmissibleByEta
    (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R) :
    IsHigherDependentOriginationAdmissible (W := physicalMarks) localizedFaceAtlas R ↔
      ∀ {s t : Site} (p q : Kuu.F112.Physical.Zigzag s t),
        Nonempty (KUOS.Architecture.DependentOriginationEtaV4.physicalImage p ≅
          KUOS.Architecture.DependentOriginationEtaV4.physicalImage q) →
            uniquePhysicalComparison R D p q :=
  (admissibleIffNerve physicalMarks localizedFaceAtlas physicalIso physicalNonempty R).trans
    (physicalRepresentationIff R D)

end Physical

end
#print axioms withMembership
#print axioms withMembership_forget
#print axioms presentationIffExtension
#print axioms presentationIffAllChoices
#print axioms presentationIffOneChoice
#print axioms presentationWhitehead
#print axioms presentationRestriction
#print axioms presentationReverse
#print axioms presentationRestriction_forget
#print axioms presentationRestriction_obj
#print axioms presentationCoherent
#print axioms presentationUnit
#print axioms presentationCounit
#print axioms presentationUniversal
#print axioms admissibleIffPresentation
#print axioms admissibleIffFactorization
#print axioms admissibleIffExtension
#print axioms admissibleIffAllChoices
#print axioms admissibleIffOneChoice
#print axioms admissibleIffNerve
#print axioms admissibleWhitehead
#print axioms admissibleRestriction
#print axioms admissibleReverse
#print axioms admissibleRestriction_forget
#print axioms admissibleRestriction_obj
#print axioms admissibleCoherent
#print axioms admissibleUnit
#print axioms admissibleCounit
#print axioms catUniversal
#print axioms obstruction
#print axioms weakBoundary
#print axioms physicalAdmissibleWhitehead
#print axioms physicalAdmissibleCoherent
#print axioms physicalAdmissibleUnit
#print axioms physicalAdmissibleCounit
#print axioms physicalAdmissibleLegs
#print axioms physicalAdmissibleIff
#print axioms physicalAdmissibleByEta
end KUOS.Architecture.DependentOriginationEtaV28
