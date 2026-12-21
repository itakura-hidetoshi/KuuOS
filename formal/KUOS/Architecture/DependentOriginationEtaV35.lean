import KUOS.Architecture.DependentOriginationEtaV34

/-! Idempotent stack reflection, multiplication and component comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV35
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.DependentOriginationExactLiftableActualLiftBiadjunctionTriangulatorsV5_58.Generic
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63

open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.Architecture.DependentOriginationEtaV34
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u v a b
variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

def endo := (reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion J)

def expansion : Pseudofunctor.StrongTrans (endo.{u,v,a,b} J hi)
    ((endo J hi).comp (endo J hi)) where
  app A := (unitInto.{u,v,a,b} J hi).app ((endo.{u,v,a,b} J hi).obj A)
  naturality p := (unitInto.{u,v,a,b} J hi).naturality ((endo.{u,v,a,b} J hi).map p)
  naturality_naturality m := (unitInto.{u,v,a,b} J hi).naturality_naturality ((endo.{u,v,a,b} J hi).map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id (endo.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) A
    have t : ((Pseudofunctor.comp (endo.{u,v,a,b} J hi) (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}))).mapId A).hom =
        ((endo.{u,v,a,b} J hi).mapId A).hom := by
      change ((endo.{u,v,a,b} J hi).mapId A).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (endo.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) p q
    have t : ((Pseudofunctor.comp (endo.{u,v,a,b} J hi) (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}))).mapComp p q).hom =
        ((endo.{u,v,a,b} J hi).mapComp p q).hom := by
      change ((endo.{u,v,a,b} J hi).mapComp p q).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t] at h
    exact h

def doubling : Bicategory.Equivalence (endo.{u,v,a,b} J hi)
    ((endo J hi).comp (endo J hi)) := by
  let t := expansion.{u,v,a,b} J hi
  let r : ∀ A, ((endo.{u,v,a,b} J hi).comp (endo J hi)).obj A ⟶ (endo J hi).obj A :=
    fun A => (iterate J A hi).inv
  let D : ∀ A, Bicategory.Adjunction (t.app A) (r A) :=
    fun A => nativeAdjunctionOfEquivalence (iterate J A hi)
  letI : ∀ A, IsIso (D A).unit := fun A => by
    change IsIso (iterate J A hi).unit.hom
    infer_instance
  letI : ∀ A, IsIso (D A).counit := fun A => by
    change IsIso (iterate J A hi).counit.hom
    infer_instance
  exact mateEquivalence t r D

def multiply : Pseudofunctor.StrongTrans ((endo.{u,v,a,b} J hi).comp (endo J hi))
    (endo J hi) := (doubling J hi).inv

variable (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})

theorem multiplyApp :
    (multiply J hi).app A =
      ((stackCounit J hi).app ((reflector J hi).obj A)).hom := rfl

theorem expansionApp :
    (doubling J hi).hom.app A = (unitInto J hi).app ((endo J hi).obj A) := rfl

def outerUnit :
    (unitInto J hi).app ((endo J hi).obj A) ≫ (multiply J hi).app A ≅
      𝟙 ((endo J hi).obj A) :=
  (iterate J A hi).unit.symm

def innerUnit :
    (endo J hi).map ((unitInto J hi).app A) ≫ (multiply J hi).app A ≅
      𝟙 ((endo J hi).obj A) :=
  whiskerRightIso (diagonalExchange J A) ((multiply J hi).app A) ≪≫ outerUnit J hi A

def inverseLaw :
    (multiply J hi).app A ≫ (unitInto J hi).app ((endo J hi).obj A) ≅
      𝟙 ((endo J hi).obj ((endo J hi).obj A)) :=
  (iterate J A hi).counit

def associativity :
    (endo J hi).map ((multiply J hi).app A) ≫ (multiply J hi).app A ≅
      (multiply J hi).app ((endo J hi).obj A) ≫ (multiply J hi).app A := by
  let e := stackCounit.{u,v,a,b} J hi
  let h := e.app ((reflector J hi).obj A)
  let c := e.naturality h
  have h₁ := congrArg InducedBicategory.Hom₂.hom c.hom_inv_id
  have h₂ := congrArg InducedBicategory.Hom₂.hom c.inv_hom_id
  exact {
    hom := c.hom.hom
    inv := c.inv.hom
    hom_inv_id := h₁
    inv_hom_id := h₂ }

theorem unitComponent :
    (doubling J hi).unit.hom.as.app A = (outerUnit J hi A).inv := rfl

theorem counitComponent :
    (doubling J hi).counit.hom.as.app A = (inverseLaw J hi A).hom := rfl

theorem compatibleTriangles :
    forwardInterchanger.{u,v,a,b} J hi = forwardPaste J hi ∧
    reverseInterchanger.{u,v,a,b} J hi = reversePaste J hi :=
  ⟨forwardSwallowtail J hi, reverseSwallowtail J hi⟩

end
#print axioms endo
#print axioms expansion
#print axioms doubling
#print axioms multiply
#print axioms multiplyApp
#print axioms expansionApp
#print axioms outerUnit
#print axioms innerUnit
#print axioms inverseLaw
#print axioms associativity
#print axioms unitComponent
#print axioms counitComponent
#print axioms compatibleTriangles
end KUOS.Architecture.DependentOriginationEtaV35
