import KUOS.Architecture.DependentOriginationEtaV22
import KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89

/-! Whitehead biequivalence certificate for restriction along eta.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV23

open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV20
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 12000000
noncomputable section

universe a b c d e f

def criterionOfWhitehead
    {L : Type a} [Bicategory.{c,b} L]
    {M : Type d} [Bicategory.{f,e} M]
    (E : WhiteheadBiequivalenceData L M) :
    LocalAndEssential E.forward := by
  constructor
  · intro X Y
    rw [← E.homEquiv_functor X Y]
    exact (E.homEquiv X Y).isEquivalence_functor
  · exact E.object_essentially_surjective

def whiteheadOfCriterion
    {L : Type a} [Bicategory.{c,b} L]
    {M : Type d} [Bicategory.{f,e} M]
    (F : Pseudofunctor L M) (h : LocalAndEssential F) :
    WhiteheadBiequivalenceData L M where
  forward := F
  homEquiv X Y := by
    letI : (F.mapFunctor X Y).IsEquivalence := h.1 X Y
    exact (F.mapFunctor X Y).asEquivalence
  homEquiv_functor _ _ := rfl
  object_essentially_surjective := h.2

theorem whiteheadOfCriterion_forward
    {L : Type a} [Bicategory.{c,b} L]
    {M : Type d} [Bicategory.{f,e} M]
    (F : Pseudofunctor L M) (h : LocalAndEssential F) :
    (whiteheadOfCriterion F h).forward = F :=
  rfl

theorem whiteheadCriterion_roundtrip
    {L : Type a} [Bicategory.{c,b} L]
    {M : Type d} [Bicategory.{f,e} M]
    (F : Pseudofunctor L M) (h : LocalAndEssential F) :
    LocalAndEssential (whiteheadOfCriterion F h).forward :=
  criterionOfWhitehead (whiteheadOfCriterion F h)

universe u w
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))

def etaWhiteheadBiequivalence :
    WhiteheadBiequivalenceData
      (InducedBicategory _
        (fun x : Subtype (PreservesAllInternal W A) => x.val))
      (InducedBicategory _
        (fun x : Subtype
          (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
            HasHigherLocalizationFactorization (W := W) R) => x.val)) :=
  whiteheadOfCriterion
    (etaRestriction W A hi hn)
    (etaCriterion W A hi hn)

theorem etaWhiteheadBiequivalence_forward :
    (etaWhiteheadBiequivalence W A hi hn).forward =
      etaRestriction W A hi hn :=
  rfl

theorem etaWhiteheadBiequivalence_hom
    (X Y :
      InducedBicategory _
        (fun x : Subtype (PreservesAllInternal W A) => x.val)) :
    ((etaWhiteheadBiequivalence W A hi hn).homEquiv X Y).functor =
      (etaRestriction W A hi hn).mapFunctor X Y :=
  (etaWhiteheadBiequivalence W A hi hn).homEquiv_functor X Y

theorem etaWhiteheadBiequivalence_essential
    (Z :
      InducedBicategory _
        (fun x : Subtype
          (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
            HasHigherLocalizationFactorization (W := W) R) => x.val)) :
    ∃ X, Nonempty
      (Bicategory.Equivalence
        ((etaWhiteheadBiequivalence W A hi hn).forward.obj X) Z) :=
  (etaWhiteheadBiequivalence W A hi hn).object_essentially_surjective Z

open Kuu.F112.Physical

def physicalWhiteheadBiequivalence :=
  etaWhiteheadBiequivalence
    physicalMarks localizedFaceAtlas physicalIso physicalNonempty

theorem physicalWhiteheadBiequivalence_forward :
    physicalWhiteheadBiequivalence.forward =
      etaRestriction
        physicalMarks localizedFaceAtlas physicalIso physicalNonempty :=
  rfl

theorem physicalWhiteheadBiequivalence_criterion :
    LocalAndEssential physicalWhiteheadBiequivalence.forward :=
  criterionOfWhitehead physicalWhiteheadBiequivalence

end
#print axioms criterionOfWhitehead
#print axioms whiteheadOfCriterion
#print axioms whiteheadOfCriterion_forward
#print axioms whiteheadCriterion_roundtrip
#print axioms etaWhiteheadBiequivalence
#print axioms etaWhiteheadBiequivalence_forward
#print axioms etaWhiteheadBiequivalence_hom
#print axioms etaWhiteheadBiequivalence_essential
#print axioms physicalWhiteheadBiequivalence
#print axioms physicalWhiteheadBiequivalence_forward
#print axioms physicalWhiteheadBiequivalence_criterion
end KUOS.Architecture.DependentOriginationEtaV23
