import KUOS.Architecture.DependentOriginationEtaV55Recovery

/-! Yoneda restriction to admissible generators with the required weights.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV56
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
open KUOS.Architecture.DependentOriginationEtaV54 (restrictedHasWeights reextension)
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence explicitForward)
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (E : Type w) [Bicategory.{u,u} E]
variable (R S : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)))
variable (Z : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)))

theorem restrictionAdmissible : admissible ((diagram Kᵒᵖ).comp R.val) J :=
  (unitsIffNerves R.val J hi R.property.2).mp R.property.1

theorem restrictionWeights : HasWeights ((diagram Kᵒᵖ).comp R.val) :=
  restrictedHasWeights R.val R.property.2

theorem emptyCoverConstraint (y : E) (x : K) (h : (⊥ : Sieve x) ∈ J x) :
    Nonempty ((R.val.obj (rep (op x)) ⟶ y) ≌ Discrete Unit) :=
  (emptyGeneratorTest R.val J hi R.property.2).mp R.property.1 y x h

def admObject : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) :=
  ⟨(diagram Kᵒᵖ).comp R.val, restrictionAdmissible J hi E R, restrictionWeights J hi E R⟩

def admHom : (R ⟶ S) ⥤ (admObject J hi E R ⟶ admObject J hi E S) where
  obj f := InducedBicategory.mkHom ((probeRestriction (diagram Kᵒᵖ) R.val S.val).obj f.hom)
  map m := ⟨(probeRestriction (diagram Kᵒᵖ) R.val S.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem admLocal : (admHom J hi E R S).IsEquivalence := by
  let L := forgetHom (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) R S
  let N := forgetHom (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) (admObject J hi E R) (admObject J hi E S)
  letI := L.isEquivalence_functor
  letI := N.isEquivalence_functor
  letI : (probeRestriction (diagram Kᵒᵖ) R.val S.val).IsEquivalence := by
    rw [← explicitForward R.val S.val R.property.2]
    exact (explicitEquivalence R.val S.val R.property.2).isEquivalence_functor
  letI : (admHom J hi E R S ⋙ N.functor).IsEquivalence :=
    (inferInstance : (L.functor ⋙ probeRestriction (diagram Kᵒᵖ) R.val S.val).IsEquivalence)
  exact Functor.isEquivalence_of_comp_right (admHom J hi E R S) N.functor

def admRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) where
  obj X := admObject J hi E X
  map {X Y} := (admHom J hi E X Y).obj
  map₂ {X Y} := (admHom J hi E X Y).map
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

def admExtension : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)) :=
  ⟨extension Z.val Z.property.2, (admissibleIff Z.val Z.property.2 J hi).mp Z.property.1,
    extensionPreserves Z.val Z.property.2⟩

def admReextension : Bicategory.Equivalence
    (admExtension J hi E ((admRestriction J hi E).obj R)) R := by
  apply liftEquivalence (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P)
  exact reextension R.val R.property.2

def admLift : Bicategory.Equivalence ((admRestriction J hi E).obj (admExtension J hi E Z)) Z := by
  let z := yonedaRecovery Z.val Z.property.2
  apply liftEquivalence (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := z.inv) (g := z.hom)
    z.counit.symm z.unit.symm

theorem admEssential :
    ∃ X : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)), Nonempty (Bicategory.Equivalence ((admRestriction J hi E).obj X) Z) :=
  ⟨admExtension J hi E Z, ⟨admLift J hi E Z⟩⟩

theorem admCriterion : LocalAndEssential (admRestriction J hi E) :=
  ⟨fun X Y => admLocal J hi E X Y, admEssential J hi E⟩

def admWhitehead : WhiteheadBiequivalenceData (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) E => InvertsUnits J hi P ∧ PresheafCocont P) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible F J ∧ HasWeights F) => x.val)) :=
  whiteheadOfCriterion (admRestriction J hi E) (admCriterion J hi E)

theorem admForward : (admWhitehead J hi E).forward =
    admRestriction J hi E := rfl

def admReverse := reversePseudo (admWhitehead J hi E)
def admCoherent := coherent (admWhitehead J hi E)
def admUnit := unitEquivalence (admWhitehead J hi E)
def admCounitEquiv := counitEquivalence (admWhitehead J hi E)

theorem admUniversal :
    LocalAndEssential (admRestriction J hi E) ∧
    LocalAndEssential (admReverse J hi E) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (admRestriction J hi E) (admReverse J hi E)),
      i.hom = (admCoherent J hi E).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (admReverse J hi E) (admRestriction J hi E))
        (Pseudofunctor.id _),
      j.hom = (admCoherent J hi E).datum.base.counit) ∧
    ForwardSwallowtailPredicate (admCoherent J hi E).datum
      (admCoherent J hi E).forwardInterchanger ∧
    ReverseSwallowtailPredicate (admCoherent J hi E).datum
      (admCoherent J hi E).reverseInterchanger := by
  let E := admWhitehead J hi E
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end
#print axioms restrictionAdmissible
#print axioms restrictionWeights
#print axioms emptyCoverConstraint
#print axioms admObject
#print axioms admHom
#print axioms admLocal
#print axioms admRestriction
#print axioms admExtension
#print axioms admReextension
#print axioms admLift
#print axioms admEssential
#print axioms admCriterion
#print axioms admWhitehead
#print axioms admForward
#print axioms admReverse
#print axioms admCoherent
#print axioms admUnit
#print axioms admCounitEquiv
#print axioms admUniversal
end KUOS.Architecture.DependentOriginationEtaV56
