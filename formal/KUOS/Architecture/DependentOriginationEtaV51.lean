import KUOS.Architecture.DependentOriginationEtaV50

/-! Cocontinuous localization at the stackification units.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV51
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 32000000
noncomputable section
universe u w
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (E : Type w) [Bicategory.{u,u} E]
variable (R S : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)))
variable (Z : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)))

theorem canonicalCocont (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E)
    (hu : InvertsUnits J hi P) (hc : PresheafCocont P) :
    NativeCocont ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp P) := by
  apply (stackCocontIff J hi _).mpr
  exact (equivCocont P _ (canonicalFactor J hi P hu)).mpr hc

theorem cocontFactorIff (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E) :
    (InvertsUnits J hi P ∧ PresheafCocont P) ↔
      ∃ T : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E, NativeCocont T ∧
        Nonempty (Bicategory.Equivalence P ((reflector.{u,u,u,u} J hi).comp T)) := by
  constructor
  · rintro ⟨hu, hc⟩
    exact ⟨(KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp P, canonicalCocont J hi E P hu hc, ⟨canonicalFactor J hi P hu⟩⟩
  · rintro ⟨T, hT, ⟨e⟩⟩
    exact ⟨(factorIffUnits J hi P).mp ⟨T, ⟨e⟩⟩,
      (equivCocont P _ e).mp ((stackCocontIff J hi T).mp hT)⟩

def cocontObject : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)) :=
  ⟨(pullObject J hi E R.val).val, (pullObject J hi E R.val).property,
    (stackCocontIff J hi R.val).mp R.property⟩

def cocontHom : (R ⟶ S) ⥤ (cocontObject J hi E R ⟶ cocontObject J hi E S) where
  obj f := InducedBicategory.mkHom (((pullHom J hi E R.val S.val).obj f.hom).hom)
  map m := ⟨((pullHom J hi E R.val S.val).map m.hom).hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem cocontLocal : (cocontHom J hi E R S).IsEquivalence := by
  let L := forgetHom (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) R S
  let N := forgetHom (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) (cocontObject J hi E R) (cocontObject J hi E S)
  let M := forgetHom (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P)
    (pullObject J hi E R.val) (pullObject J hi E S.val)
  letI := L.isEquivalence_functor
  letI := M.isEquivalence_functor
  letI := N.isEquivalence_functor
  letI := pullHomEquivalence J hi E R.val S.val
  letI : (cocontHom J hi E R S ⋙ N.functor).IsEquivalence :=
    (inferInstance : (L.functor ⋙ pullHom J hi E R.val S.val ⋙ M.functor).IsEquivalence)
  exact Functor.isEquivalence_of_comp_right (cocontHom J hi E R S) N.functor

def cocontPullback : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)) (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)) where
  obj X := cocontObject J hi E X
  map {X Y} := (cocontHom J hi E X Y).obj
  map₂ {X Y} := (cocontHom J hi E X Y).map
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

def canonicalObject : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)) :=
  ⟨(KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp Z.val, canonicalCocont J hi E Z.val Z.property.1 Z.property.2⟩

def canonicalLift :
    Bicategory.Equivalence ((cocontPullback J hi E).obj (canonicalObject J hi E Z)) Z := by
  let z := canonicalFactor J hi Z.val Z.property.1
  apply liftEquivalence (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := z.inv) (g := z.hom)
    z.counit.symm z.unit.symm

theorem cocontEssential :
    ∃ X : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)), Nonempty (Bicategory.Equivalence ((cocontPullback J hi E).obj X) Z) :=
  ⟨canonicalObject J hi E Z, ⟨canonicalLift J hi E Z⟩⟩

theorem cocontCriterion : LocalAndEssential (cocontPullback J hi E) :=
  ⟨fun X Y => cocontLocal J hi E X Y, cocontEssential J hi E⟩

def cocontWhitehead : WhiteheadBiequivalenceData (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) E => NativeCocont R) => x.val)) (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)) :=
  whiteheadOfCriterion (cocontPullback J hi E) (cocontCriterion J hi E)

theorem cocontForward : (cocontWhitehead J hi E).forward =
    cocontPullback J hi E := rfl

def cocontReverse := reversePseudo (cocontWhitehead J hi E)
def cocontCoherent := coherent (cocontWhitehead J hi E)
def cocontUnit := unitEquivalence (cocontWhitehead J hi E)
def cocontCounitEquiv := counitEquivalence (cocontWhitehead J hi E)

theorem cocontUniversal :
    LocalAndEssential (cocontPullback J hi E) ∧
    LocalAndEssential (cocontReverse J hi E) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (cocontPullback J hi E) (cocontReverse J hi E)),
      i.hom = (cocontCoherent J hi E).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (cocontReverse J hi E) (cocontPullback J hi E))
        (Pseudofunctor.id _),
      j.hom = (cocontCoherent J hi E).datum.base.counit) ∧
    ForwardSwallowtailPredicate (cocontCoherent J hi E).datum
      (cocontCoherent J hi E).forwardInterchanger ∧
    ReverseSwallowtailPredicate (cocontCoherent J hi E).datum
      (cocontCoherent J hi E).reverseInterchanger := by
  let E := cocontWhitehead J hi E
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end
#print axioms canonicalCocont
#print axioms cocontFactorIff
#print axioms cocontObject
#print axioms cocontHom
#print axioms cocontLocal
#print axioms cocontPullback
#print axioms canonicalObject
#print axioms canonicalLift
#print axioms cocontEssential
#print axioms cocontCriterion
#print axioms cocontWhitehead
#print axioms cocontForward
#print axioms cocontReverse
#print axioms cocontCoherent
#print axioms cocontUnit
#print axioms cocontCounitEquiv
#print axioms cocontUniversal
end KUOS.Architecture.DependentOriginationEtaV51
