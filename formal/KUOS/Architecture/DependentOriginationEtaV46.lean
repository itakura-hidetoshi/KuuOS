import KUOS.Architecture.DependentOriginationEtaV45

/-! Coherent localization at the units of stackification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV46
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

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 32000000
noncomputable section
universe u v a b w x y l m n
variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)
variable (E : Type w) [Bicategory.{x,y} E]
variable (R S : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) E)

def pullObject : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E => InvertsUnits J hi P) => x.val)) :=
  ⟨(reflector.{u,v,a,b} J hi).comp R,
    fun A => mapInverse R _ (liftedArrow J hi _ (unitInverted J hi A))⟩

def pullHom : (R ⟶ S) ⥤ (pullObject J hi E R ⟶ pullObject J hi E S) where
  obj f := InducedBicategory.mkHom ((probeRestriction (reflector.{u,v,a,b} J hi) R S).obj f)
  map m := ⟨(probeRestriction (reflector.{u,v,a,b} J hi) R S).map m⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem pullHomEquivalence : (pullHom J hi E R S).IsEquivalence := by
  let N := forgetHom (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E => InvertsUnits J hi P) (pullObject J hi E R) (pullObject J hi E S)
  letI : N.functor.IsEquivalence := N.isEquivalence_functor
  letI : (pullHom J hi E R S ⋙ N.functor).IsEquivalence :=
    localEquivalence J hi R S
  exact Functor.isEquivalence_of_comp_right (pullHom J hi E R S) N.functor

def stackPullback : Pseudofunctor (Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) E) (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E => InvertsUnits J hi P) => x.val)) where
  obj X := pullObject J hi E X
  map {X Y} := (pullHom J hi E X Y).obj
  map₂ {X Y} := (pullHom J hi E X Y).map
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

theorem stackEssential (Z : (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E => InvertsUnits J hi P) => x.val))) :
    ∃ X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) E, Nonempty (Bicategory.Equivalence ((stackPullback.{u,v,a,b,w,x,y} J hi E).obj X) Z) := by
  let z := canonicalFactor J hi Z.val Z.property
  refine ⟨(KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp Z.val, ⟨?_⟩⟩
  apply liftEquivalence (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E => InvertsUnits J hi P)
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := z.inv) (g := z.hom)
    z.counit.symm z.unit.symm

theorem stackCriterion : LocalAndEssential (stackPullback.{u,v,a,b,w,x,y} J hi E) :=
  ⟨fun X Y => pullHomEquivalence J hi E X Y, stackEssential J hi E⟩

def stackWhitehead : WhiteheadBiequivalenceData (Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) E) (InducedBicategory _ (fun x : Subtype (fun P : Pseudofunctor (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) E => InvertsUnits J hi P) => x.val)) :=
  whiteheadOfCriterion (stackPullback.{u,v,a,b,w,x,y} J hi E) (stackCriterion J hi E)

theorem stackForward : (stackWhitehead.{u,v,a,b,w,x,y} J hi E).forward =
    stackPullback.{u,v,a,b,w,x,y} J hi E := rfl

def stackReverse := reversePseudo (stackWhitehead.{u,v,a,b,w,x,y} J hi E)
def stackCoherent := coherent (stackWhitehead.{u,v,a,b,w,x,y} J hi E)
def stackUnit := unitEquivalence (stackWhitehead.{u,v,a,b,w,x,y} J hi E)
def stackCounitEquiv := counitEquivalence (stackWhitehead.{u,v,a,b,w,x,y} J hi E)

theorem stackUniversal :
    LocalAndEssential (stackPullback.{u,v,a,b,w,x,y} J hi E) ∧
    LocalAndEssential (stackReverse.{u,v,a,b,w,x,y} J hi E) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (stackPullback.{u,v,a,b,w,x,y} J hi E) (stackReverse.{u,v,a,b,w,x,y} J hi E)),
      i.hom = (stackCoherent.{u,v,a,b,w,x,y} J hi E).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (stackReverse.{u,v,a,b,w,x,y} J hi E) (stackPullback.{u,v,a,b,w,x,y} J hi E))
        (Pseudofunctor.id _),
      j.hom = (stackCoherent.{u,v,a,b,w,x,y} J hi E).datum.base.counit) ∧
    ForwardSwallowtailPredicate (stackCoherent.{u,v,a,b,w,x,y} J hi E).datum
      (stackCoherent.{u,v,a,b,w,x,y} J hi E).forwardInterchanger ∧
    ReverseSwallowtailPredicate (stackCoherent.{u,v,a,b,w,x,y} J hi E).datum
      (stackCoherent.{u,v,a,b,w,x,y} J hi E).reverseInterchanger := by
  let E := stackWhitehead.{u,v,a,b,w,x,y} J hi E
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end
#print axioms pullObject
#print axioms pullHom
#print axioms pullHomEquivalence
#print axioms stackPullback
#print axioms stackEssential
#print axioms stackCriterion
#print axioms stackWhitehead
#print axioms stackForward
#print axioms stackReverse
#print axioms stackCoherent
#print axioms stackUnit
#print axioms stackCounitEquiv
#print axioms stackUniversal
end KUOS.Architecture.DependentOriginationEtaV46
