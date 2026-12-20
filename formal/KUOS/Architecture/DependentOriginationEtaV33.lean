import KUOS.Architecture.DependentOriginationEtaV32
import KUOS.Architecture.DependentOriginationEtaV27
import Mathlib.CategoryTheory.Pi.Basic

/-! The stack counit by mates and both triangle modifications.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV33
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleV5_55
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleModificationV5_56
open KUOS.Architecture.DependentOriginationEtaV3

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
universe u v a b

variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

def stackPoint (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) : Bicategory.Equivalence T (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)).obj T) :=
  liftEquivalence (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) (fixed J T.val T.property)

def stackReturn : Pseudofunctor.StrongTrans (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val))) ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)) where
  app T := (stackPoint J hi T).hom
  naturality {T U} p := {
    hom := ⟨((unitInto.{u,v,a,b} J hi).naturality p.hom).hom⟩
    inv := ⟨((unitInto.{u,v,a,b} J hi).naturality p.hom).inv⟩
    hom_inv_id := by apply InducedBicategory.hom₂_ext; exact ((unitInto.{u,v,a,b} J hi).naturality p.hom).hom_inv_id
    inv_hom_id := by apply InducedBicategory.hom₂_ext; exact ((unitInto.{u,v,a,b} J hi).naturality p.hom).inv_hom_id }
  naturality_naturality m := by
    apply InducedBicategory.hom₂_ext
    exact (unitInto.{u,v,a,b} J hi).naturality_naturality m.hom
  naturality_id T := by
    apply InducedBicategory.hom₂_ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    change 𝟙 x ≫ (𝟙 _ ≫ 𝟙 _) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp]
  naturality_comp p q := by
    apply InducedBicategory.hom₂_ext
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x i
    let y := (p.hom.app X).toFunctor.obj x
    change 𝟙 _ ≫ (𝟙 _ ≫ 𝟙 _) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ (q.hom.app X).toFunctor.map (𝟙 y) ≫ 𝟙 _
    rw [(q.hom.app X).toFunctor.map_id y]
    simp only [Category.id_comp]

def stackEquivalence : Bicategory.Equivalence (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val))) ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)) := by
  let t := (stackReturn.{u,v,a,b} J hi)
  let r : ∀ T, ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)).obj T ⟶ T := fun T => (stackPoint J hi T).inv
  let D : ∀ T, Bicategory.Adjunction (t.app T) (r T) :=
    fun T => nativeAdjunctionOfEquivalence (stackPoint J hi T)
  letI : ∀ T, IsIso (D T).unit := fun T => by
    change IsIso (stackPoint J hi T).unit.hom
    infer_instance
  letI : ∀ T, IsIso (D T).counit := fun T => by
    change IsIso (stackPoint J hi T).counit.hom
    infer_instance
  exact mateEquivalence t r D

def stackCounit : Pseudofunctor.StrongTrans ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)) (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val))) :=
  (stackEquivalence.{u,v,a,b} J hi).inv

theorem counitApp (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) :
    (stackCounit.{u,v,a,b} J hi).app T = (stackPoint J hi T).inv := rfl

theorem returnApp (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) :
    ((stackEquivalence.{u,v,a,b} J hi).hom.app T).hom = (unitInto.{u,v,a,b} J hi).app T.val := rfl

def contraction (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) :
    (stackEquivalence.{u,v,a,b} J hi).hom.app T ≫ (stackCounit.{u,v,a,b} J hi).app T ≅ 𝟙 T where
  hom := (stackEquivalence.{u,v,a,b} J hi).unit.inv.as.app T
  inv := (stackEquivalence.{u,v,a,b} J hi).unit.hom.as.app T
  hom_inv_id := congrArg (fun m => (Pseudofunctor.StrongTrans.Hom.as m).app T) (stackEquivalence.{u,v,a,b} J hi).unit.inv_hom_id
  inv_hom_id := congrArg (fun m => (Pseudofunctor.StrongTrans.Hom.as m).app T) (stackEquivalence.{u,v,a,b} J hi).unit.hom_inv_id

/-- The restricted unit followed by the counit, viewed through the full inclusion. -/
def rightTriangle : Pseudofunctor.StrongTrans (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) where
  app T := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).map ((stackEquivalence.{u,v,a,b} J hi).hom.app T ≫ (stackCounit.{u,v,a,b} J hi).app T)
  naturality p := {
    hom := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).map₂ ((Pseudofunctor.StrongTrans.vcomp (stackEquivalence.{u,v,a,b} J hi).hom (stackEquivalence.{u,v,a,b} J hi).inv).naturality p).hom
    inv := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).map₂ ((Pseudofunctor.StrongTrans.vcomp (stackEquivalence.{u,v,a,b} J hi).hom (stackEquivalence.{u,v,a,b} J hi).inv).naturality p).inv
    hom_inv_id := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackEquivalence.{u,v,a,b} J hi).hom (stackEquivalence.{u,v,a,b} J hi).inv).naturality p).hom_inv_id
    inv_hom_id := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackEquivalence.{u,v,a,b} J hi).hom (stackEquivalence.{u,v,a,b} J hi).inv).naturality p).inv_hom_id }
  naturality_naturality m := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackEquivalence.{u,v,a,b} J hi).hom (stackEquivalence.{u,v,a,b} J hi).inv).naturality_naturality m)
  naturality_id T := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackEquivalence.{u,v,a,b} J hi).hom (stackEquivalence.{u,v,a,b} J hi).inv).naturality_id T)
  naturality_comp p q := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackEquivalence.{u,v,a,b} J hi).hom (stackEquivalence.{u,v,a,b} J hi).inv).naturality_comp p q)

theorem rightApp (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) :
    (rightTriangle J hi).app T = (unitInto.{u,v,a,b} J hi).app ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).obj T) ≫ (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).map ((stackCounit.{u,v,a,b} J hi).app T) := rfl

def rightModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J))
      (Pseudofunctor.StrongTrans.homCategory (F := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) (G := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)))
      (rightTriangle.{u,v,a,b} J hi) (Pseudofunctor.StrongTrans.id (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := (rightTriangle.{u,v,a,b} J hi)) (θ := (Pseudofunctor.StrongTrans.id (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J))) (fun T =>
    (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) T T).functor.mapIso (contraction J hi T)) ?_
  intro T U p
  exact congrArg InducedBicategory.Hom₂.hom ((stackEquivalence.{u,v,a,b} J hi).unit.inv.as.naturality p)

def leftUnitLeg : Pseudofunctor.StrongTrans (reflector.{u,v,a,b} J hi)
    (Pseudofunctor.comp (Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) (reflector.{u,v,a,b} J hi)) where
  app A := (reflector.{u,v,a,b} J hi).map ((unitInto.{u,v,a,b} J hi).app A)
  naturality p := StrongTransPostcomposition.naturalityIso (reflector.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) p
  naturality_naturality m :=
    StrongTransPostcomposition.naturality_naturality (reflector.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) m
  naturality_id A := by
    have h := StrongTransPostcomposition.naturality_id (reflector.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) A
    have t : ((Pseudofunctor.comp (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) (reflector.{u,v,a,b} J hi)).mapId A).hom =
        ((reflector.{u,v,a,b} J hi).mapId A).hom := by
      change (reflector.{u,v,a,b} J hi).map₂ (𝟙 (𝟙 A)) ≫ ((reflector.{u,v,a,b} J hi).mapId A).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPostcomposition.naturality_comp (reflector.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) p q
    have t : ((Pseudofunctor.comp (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) (reflector.{u,v,a,b} J hi)).mapComp p q).hom =
        ((reflector.{u,v,a,b} J hi).mapComp p q).hom := by
      change (reflector.{u,v,a,b} J hi).map₂ (𝟙 (p ≫ q)) ≫ ((reflector.{u,v,a,b} J hi).mapComp p q).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h

def leftCounitLeg : Pseudofunctor.StrongTrans
    (Pseudofunctor.comp (Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) (reflector.{u,v,a,b} J hi)) (reflector.{u,v,a,b} J hi) where
  app A := (stackCounit.{u,v,a,b} J hi).app ((reflector.{u,v,a,b} J hi).obj A)
  naturality p := (stackCounit.{u,v,a,b} J hi).naturality ((reflector.{u,v,a,b} J hi).map p)
  naturality_naturality m := (stackCounit.{u,v,a,b} J hi).naturality_naturality ((reflector.{u,v,a,b} J hi).map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id (reflector.{u,v,a,b} J hi) (stackCounit.{u,v,a,b} J hi) A
    have t : ((Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)))).mapId A).hom =
        ((reflector.{u,v,a,b} J hi).mapId A).hom := by
      change ((reflector.{u,v,a,b} J hi).mapId A).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapId_hom (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (reflector.{u,v,a,b} J hi) A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (reflector.{u,v,a,b} J hi) (stackCounit.{u,v,a,b} J hi) p q
    have t : ((Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)))).mapComp p q).hom =
        ((reflector.{u,v,a,b} J hi).mapComp p q).hom := by
      change ((reflector.{u,v,a,b} J hi).mapComp p q).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapComp_hom (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (reflector.{u,v,a,b} J hi) p q] at h
    exact h

def leftModelLeg : Pseudofunctor.StrongTrans
    (reflector.{u,v,a,b} J hi) (Pseudofunctor.comp (Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) (reflector.{u,v,a,b} J hi)) where
  app A := (stackReturn.{u,v,a,b} J hi).app ((reflector.{u,v,a,b} J hi).obj A)
  naturality p := (stackReturn.{u,v,a,b} J hi).naturality ((reflector.{u,v,a,b} J hi).map p)
  naturality_naturality m := (stackReturn.{u,v,a,b} J hi).naturality_naturality ((reflector.{u,v,a,b} J hi).map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id (reflector.{u,v,a,b} J hi) (stackReturn.{u,v,a,b} J hi) A
    have t : ((Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)))).mapId A).hom =
        ((reflector.{u,v,a,b} J hi).mapId A).hom := by
      change ((reflector.{u,v,a,b} J hi).mapId A).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapId_hom (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (reflector.{u,v,a,b} J hi) A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (reflector.{u,v,a,b} J hi) (stackReturn.{u,v,a,b} J hi) p q
    have t : ((Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)))).mapComp p q).hom =
        ((reflector.{u,v,a,b} J hi).mapComp p q).hom := by
      change ((reflector.{u,v,a,b} J hi).mapComp p q).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapComp_hom (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (reflector.{u,v,a,b} J hi) p q] at h
    exact h

def diagonalExchange (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    onStrong J A (reflectSystem J A) (diagonal J A) ≅ diagonal J (reflectSystem J A) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun _ => Iso.refl _) ?_
  intro X Y f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i j
  change 𝟙 _ ≫ 𝟙 _ = 𝟙 _ ≫ (A.map f).toFunctor.map (𝟙 (x (back J f j)))
  rw [(A.map f).toFunctor.map_id (x (back J f j))]

def exchange (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    (leftUnitLeg J hi).app A ≅ (leftModelLeg J hi).app A where
  hom := ⟨(diagonalExchange J A).hom⟩
  inv := ⟨(diagonalExchange J A).inv⟩
  hom_inv_id := by apply InducedBicategory.hom₂_ext; exact (diagonalExchange J A).hom_inv_id
  inv_hom_id := by apply InducedBicategory.hom₂_ext; exact (diagonalExchange J A).inv_hom_id

def exchangeModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (reflector.{u,v,a,b} J hi) (Pseudofunctor.comp (Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) (reflector.{u,v,a,b} J hi)))
      (Pseudofunctor.StrongTrans.homCategory (F := (reflector.{u,v,a,b} J hi)) (G := (Pseudofunctor.comp (Pseudofunctor.comp (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) (reflector.{u,v,a,b} J hi))))
      (leftUnitLeg.{u,v,a,b} J hi) (leftModelLeg J hi) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := (leftUnitLeg.{u,v,a,b} J hi)) (θ := (leftModelLeg J hi)) (exchange J hi) ?_
  intro A B p
  apply InducedBicategory.hom₂_ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i j
  change 𝟙 _ ≫ 𝟙 _ = (𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ (p.app X).toFunctor.map (𝟙 (x j))
  rw [(p.app X).toFunctor.map_id (x j)]
  simp only [Category.id_comp]

def leftTriangle : Pseudofunctor.StrongTrans (reflector.{u,v,a,b} J hi) (reflector.{u,v,a,b} J hi) :=
  Pseudofunctor.StrongTrans.vcomp (leftUnitLeg J hi) (leftCounitLeg J hi)

theorem leftApp (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    (leftTriangle J hi).app A = (reflector.{u,v,a,b} J hi).map ((unitInto.{u,v,a,b} J hi).app A) ≫ (stackCounit.{u,v,a,b} J hi).app ((reflector.{u,v,a,b} J hi).obj A) := rfl

def modelModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (reflector.{u,v,a,b} J hi) (reflector.{u,v,a,b} J hi))
      (Pseudofunctor.StrongTrans.homCategory (F := (reflector.{u,v,a,b} J hi)) (G := (reflector.{u,v,a,b} J hi)))
      (Pseudofunctor.StrongTrans.vcomp (leftModelLeg.{u,v,a,b} J hi) (leftCounitLeg J hi)) (Pseudofunctor.StrongTrans.id (reflector.{u,v,a,b} J hi)) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := (Pseudofunctor.StrongTrans.vcomp (leftModelLeg.{u,v,a,b} J hi) (leftCounitLeg J hi))) (θ := (Pseudofunctor.StrongTrans.id (reflector.{u,v,a,b} J hi))) (fun A => contraction J hi ((reflector.{u,v,a,b} J hi).obj A)) ?_
  intro A B p
  exact (stackEquivalence.{u,v,a,b} J hi).unit.inv.as.naturality ((reflector.{u,v,a,b} J hi).map p)

def leftModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (reflector.{u,v,a,b} J hi) (reflector.{u,v,a,b} J hi))
      (Pseudofunctor.StrongTrans.homCategory (F := (reflector.{u,v,a,b} J hi)) (G := (reflector.{u,v,a,b} J hi)))
      (leftTriangle.{u,v,a,b} J hi) (Pseudofunctor.StrongTrans.id (reflector.{u,v,a,b} J hi)) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := (reflector.{u,v,a,b} J hi)) (G := (reflector.{u,v,a,b} J hi))
  exact (Bicategory.postcomp (reflector.{u,v,a,b} J hi) (leftCounitLeg J hi)).mapIso (exchangeModification J hi) ≪≫
    modelModification J hi

end
#print axioms stackPoint
#print axioms stackReturn
#print axioms stackEquivalence
#print axioms stackCounit
#print axioms counitApp
#print axioms returnApp
#print axioms contraction
#print axioms rightTriangle
#print axioms rightApp
#print axioms rightModification
#print axioms leftUnitLeg
#print axioms leftCounitLeg
#print axioms leftModelLeg
#print axioms diagonalExchange
#print axioms exchange
#print axioms exchangeModification
#print axioms leftTriangle
#print axioms leftApp
#print axioms modelModification
#print axioms leftModification
end KUOS.Architecture.DependentOriginationEtaV33
