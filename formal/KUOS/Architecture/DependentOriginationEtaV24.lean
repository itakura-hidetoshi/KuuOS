import KUOS.Architecture.DependentOriginationEtaV23
import KUOS.DependentOriginationExactLiftableActualLiftSourceUnitV5_50

/-! Chosen inverse hom equivalences and their coherent target model.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInversePrelaxV5_46
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseNaturalityV5_47
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInversePseudofunctorV5_48
open KUOS.DependentOriginationExactLiftableActualLiftTargetCounitV5_49
open KUOS.DependentOriginationExactLiftableActualLiftSourceUnitV5_50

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

section Inverse
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  (E : WhiteheadBiequivalenceData L M)

def representative (X : M) : L :=
  Classical.choose (E.object_essentially_surjective X)

def cover (X : M) : Bicategory.Equivalence (E.forward.obj (representative E X)) X :=
  Classical.choice (Classical.choose_spec (E.object_essentially_surjective X))

/-- Keep the forward action definitionally equal to the actual hom functor. -/
def localEquiv (X Y : L) :
    CategoryTheory.Equivalence (X ⟶ Y) (E.forward.obj X ⟶ E.forward.obj Y) := by
  letI := (criterionOfWhitehead E).1 X Y
  exact (E.forward.mapFunctor X Y).asEquivalence

def targetLax : LaxFunctor M M where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun X => E.forward.obj (representative E X))
    (fun X Y => Conjugation.homFunctor (cover E X) (cover E Y))
  mapId X := (Conjugation.idIso (cover E X)).inv
  mapComp {X Y Z} p q := (Conjugation.compIso (cover E X) (cover E Y) (cover E Z) p q).inv
  mapComp_naturality_left := by
    intro X Y Z p p' m q
    exact ((ConjugationNaturality.compNatIsoLeft
      (cover E X) (cover E Y) (cover E Z) q).hom.naturality m).symm
  mapComp_naturality_right := by
    intro X Y Z p q q' m
    exact ((ConjugationNaturality.compNatIsoRight
      (cover E X) (cover E Y) (cover E Z) p).hom.naturality m).symm
  map₂_associator := by
    intro X Y Z T p q r
    exact ConjugationCoherence.associator (cover E X) (cover E Y)
      (cover E Z) (cover E T) p q r
  map₂_leftUnitor := by
    intro X Y p
    exact ConjugationCoherence.leftUnitor_inv (cover E X) (cover E Y) p
  map₂_rightUnitor := by
    intro X Y p
    exact ConjugationCoherence.rightUnitor_inv (cover E X) (cover E Y) p

def targetModel : Pseudofunctor M M :=
  Pseudofunctor.mkOfLax (targetLax E)
    { mapIdIso := fun X => Conjugation.idIso (cover E X)
      mapCompIso := fun {X Y Z} p q =>
        Conjugation.compIso (cover E X) (cover E Y) (cover E Z) p q
      mapIdIso_inv := by intro X; rfl
      mapCompIso_inv := by intro X Y Z p q; rfl }

def modelCounit : Pseudofunctor.StrongTrans (targetModel E) (Pseudofunctor.id M) where
  app X := (cover E X).hom
  naturality {X Y} p := ConjugationCounit.naturalityIso (cover E X) (cover E Y) p
  naturality_naturality {X Y _ _} m := ConjugationCounit.naturality (cover E X) (cover E Y) m
  naturality_id X :=
    (ConjugationCounit.naturality_hom_comp_whiskerLeft_id
      (cover E X) (cover E X) (𝟙 X)).trans (ConjugationCounit.id (cover E X))
  naturality_comp {X Y Z} p q :=
    (ConjugationCounit.naturality_hom_comp_whiskerLeft_id
      (cover E X) (cover E Z) (p ≫ q)).trans
        (ConjugationCounit.comp (cover E X) (cover E Y) (cover E Z) p q)

def modelReturn : Pseudofunctor.StrongTrans (Pseudofunctor.id M) (targetModel E) where
  app X := (cover E X).inv
  naturality {X Y} p := ConjugationUnit.naturalityIso (cover E X) (cover E Y) p
  naturality_naturality {X Y _ _} m := ConjugationUnit.naturality (cover E X) (cover E Y) m
  naturality_id X := ConjugationUnit.id (cover E X)
  naturality_comp {X Y Z} p q := ConjugationUnit.comp (cover E X) (cover E Y) (cover E Z) p q

def inverseHom (X Y : M) :
    CategoryTheory.Equivalence (X ⟶ Y) (representative E X ⟶ representative E Y) :=
  ((densityPre (cover E X) Y).trans
    (densityPost (E.forward.obj (representative E X)) (cover E Y))).trans
      (localEquiv E (representative E X) (representative E Y)).symm

def inverseAction : PrelaxFunctor M L :=
  PrelaxFunctor.mkOfHomFunctors (representative E) (fun X Y => (inverseHom E X Y).functor)

theorem inverseLocal (X Y : M) : ((inverseAction E).mapFunctor X Y).IsEquivalence :=
  (inverseHom E X Y).isEquivalence_functor

/-- The local counit compares the actual lifted image with conjugation,
naturally in arbitrary, possibly noninvertible 2-cells. -/
def comparison (X Y : M) :
    (inverseAction E).mapFunctor X Y ⋙
      E.forward.mapFunctor (representative E X) (representative E Y) ≅
        (targetModel E).mapFunctor X Y :=
  CategoryTheory.Functor.isoWhiskerLeft
    (Conjugation.homFunctor (cover E X) (cover E Y))
    (localEquiv E (representative E X) (representative E Y)).counitIso

variable {X Y Z : M}

theorem comparisonNatural {p q : X ⟶ Y} (m : p ⟶ q) :
    E.forward.map₂ ((inverseAction E).map₂ m) ≫ ((comparison E X Y).app q).hom =
      ((comparison E X Y).app p).hom ≫ (targetModel E).map₂ m :=
  (comparison E X Y).hom.naturality m

def unitImage (X : M) :
    E.forward.map ((inverseAction E).map (𝟙 X)) ≅ E.forward.map (𝟙 (representative E X)) :=
  (comparison E X X).app (𝟙 X) ≪≫ (targetModel E).mapId X ≪≫
    (E.forward.mapId (representative E X)).symm

def pairImage (p : X ⟶ Y) (q : Y ⟶ Z) :
    E.forward.map ((inverseAction E).map (p ≫ q)) ≅
      E.forward.map ((inverseAction E).map p ≫ (inverseAction E).map q) :=
  (comparison E X Z).app (p ≫ q) ≪≫ (targetModel E).mapComp p q ≪≫
    Bicategory.whiskerRightIso ((comparison E X Y).app p).symm ((targetModel E).map q) ≪≫
    Bicategory.whiskerLeftIso (E.forward.map ((inverseAction E).map p))
      ((comparison E Y Z).app q).symm ≪≫
    (E.forward.mapComp ((inverseAction E).map p) ((inverseAction E).map q)).symm

def inverseId (X : M) : (inverseAction E).map (𝟙 X) ≅ 𝟙 (representative E X) := by
  let F := E.forward.mapFunctor (representative E X) (representative E X)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.preimageIso (unitImage E X)

def inverseComp (p : X ⟶ Y) (q : Y ⟶ Z) :
    (inverseAction E).map (p ≫ q) ≅ (inverseAction E).map p ≫ (inverseAction E).map q := by
  let F := E.forward.mapFunctor (representative E X) (representative E Z)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.preimageIso (pairImage E p q)

theorem inverseId_image (X : M) :
    E.forward.map₂ (inverseId E X).hom = (unitImage E X).hom := by
  let F := E.forward.mapFunctor (representative E X) (representative E X)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.map_preimage (X := (inverseAction E).map (𝟙 X))
    (Y := 𝟙 (representative E X)) (unitImage E X).hom

theorem inverseComp_image (p : X ⟶ Y) (q : Y ⟶ Z) :
    E.forward.map₂ (inverseComp E p q).hom = (pairImage E p q).hom := by
  let F := E.forward.mapFunctor (representative E X) (representative E Z)
  letI : F.IsEquivalence := (criterionOfWhitehead E).1 _ _
  exact F.map_preimage (X := (inverseAction E).map (p ≫ q))
    (Y := (inverseAction E).map p ≫ (inverseAction E).map q) (pairImage E p q).hom

end Inverse

universe u w
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (g : x ⟶ y), IsIso g)
  (hn : ∀ x, Nonempty (A.Index x))

def etaInverseAction :=
  inverseAction (etaWhiteheadBiequivalence W A hi hn)

theorem etaInverseLocal (X Y :
    InducedBicategory _ (fun x : Subtype
      (fun R : RawHigherContextualSystem.{u,u,u,u} (Context := C) =>
        HasHigherLocalizationFactorization (W := W) R) => x.val)) :
    ((etaInverseAction W A hi hn).mapFunctor X Y).IsEquivalence :=
  inverseLocal (etaWhiteheadBiequivalence W A hi hn) X Y

def etaModelCounit := modelCounit (etaWhiteheadBiequivalence W A hi hn)
def etaModelReturn := modelReturn (etaWhiteheadBiequivalence W A hi hn)

open Kuu.F112.Physical

def physicalInverseAction := inverseAction physicalWhiteheadBiequivalence

theorem physicalInverseLocal (X Y :
    InducedBicategory _ (fun x : Subtype
      (fun R : RawHigherContextualSystem.{0,0,0,0} (Context := Site) =>
        HasHigherLocalizationFactorization (W := physicalMarks) R) => x.val)) :
    (physicalInverseAction.mapFunctor X Y).IsEquivalence :=
  inverseLocal physicalWhiteheadBiequivalence X Y

end
#print axioms representative
#print axioms cover
#print axioms localEquiv
#print axioms targetLax
#print axioms targetModel
#print axioms modelCounit
#print axioms modelReturn
#print axioms inverseHom
#print axioms inverseAction
#print axioms inverseLocal
#print axioms comparison
#print axioms comparisonNatural
#print axioms unitImage
#print axioms pairImage
#print axioms inverseId
#print axioms inverseComp
#print axioms inverseId_image
#print axioms inverseComp_image
#print axioms etaInverseAction
#print axioms etaInverseLocal
#print axioms etaModelCounit
#print axioms etaModelReturn
#print axioms physicalInverseAction
#print axioms physicalInverseLocal
end KUOS.Architecture.DependentOriginationEtaV24
