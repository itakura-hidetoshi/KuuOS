import KUOS.Architecture.DependentOriginationEtaV125

/-! Stackification on small sites, universal weights and directed rewriting.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV126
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
set_option maxHeartbeats 12000000
noncomputable section
universe u v t w l

open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.Architecture.DependentOriginationEtaV125
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV53 (HasWeights admissible)
open KUOS.Architecture.DependentOriginationEtaV42 (InvertibleArrow)
open KUOS.Architecture.DependentOriginationEtaV45 (mixedAt)
open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25

section Cancellation
variable {B : Type w} [Bicategory.{u,u} B]
  {A D X Y U V : B} (p : A ⟶ D) (d : A ⟶ X) (e : D ⟶ Y) (q : X ⟶ Y)
  (r : U ⟶ V) (s : p ≫ e ≅ d ≫ q) {i j : X ⟶ U} {k l : Y ⟶ V}
  (m : i ⟶ j) (n : k ⟶ l) (a : q ≫ k ⟶ i ≫ r) (b : q ≫ l ⟶ j ≫ r)

theorem cancelOuter
    (H : ((α_ p e k).inv ≫ s.hom ▷ k ≫ (α_ d q k).hom ≫ d ◁ a ≫ (α_ d i r).inv) ≫
      (d ◁ m) ▷ r =
      p ◁ e ◁ n ≫ (α_ p e l).inv ≫ s.hom ▷ l ≫ (α_ d q l).hom ≫ d ◁ b ≫ (α_ d j r).inv) :
    d ◁ (q ◁ n ≫ b) = d ◁ (a ≫ m ▷ r) := by
  apply (cancel_epi ((α_ p e k).inv ≫ s.hom ▷ k ≫ (α_ d q k).hom)).mp
  apply (cancel_mono (α_ d j r).inv).mp
  simp only [Bicategory.whiskerLeft_comp]
  symm
  calc
    _ = ((α_ p e k).inv ≫ s.hom ▷ k ≫ (α_ d q k).hom ≫ d ◁ a ≫ (α_ d i r).inv) ≫
          (d ◁ m) ▷ r := by bicategory
    _ = _ := H
    _ = (α_ p e k).inv ≫ (p ≫ e) ◁ n ≫ s.hom ▷ l ≫ (α_ d q l).hom ≫ d ◁ b ≫
          (α_ d j r).inv := by bicategory
    _ = _ := by rw [whisker_exchange_assoc s.hom n]; bicategory
end Cancellation

open KUOS.Architecture.DependentOriginationEtaV121
section Reflection
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
local notation "L" => reflectD J (constructed J)
local notation "η₀" => unitD J (constructed J)
local notation "E₀" => stackRound J (constructed J)

def stackification := L
def stackEta := η₀
def stackCounit := (E₀).inv

section Abstract
variable (data₀ : Arrows J)
def counitFor := (stackRound J data₀).inv
def adjointHom (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (Z : StackObjects J) :=
  KUOS.Architecture.DependentOriginationEtaV53.adj (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) data₀.out data₀.edge
    (cmp J data₀) A Z

def contraction (T : StackObjects J) :
    (stackRound J data₀).hom.app T ≫ (counitFor J data₀).app T ≅ 𝟙 T where
  hom := (stackRound J data₀).unit.inv.as.app T
  inv := (stackRound J data₀).unit.hom.as.app T
  hom_inv_id := congrArg (fun m => (Pseudofunctor.StrongTrans.Hom.as m).app T) (stackRound J data₀).unit.inv_hom_id
  inv_hom_id := congrArg (fun m => (Pseudofunctor.StrongTrans.Hom.as m).app T) (stackRound J data₀).unit.hom_inv_id

/-- The restricted unit followed by the counit, viewed through the full inclusion. -/
def rightTriangle : Pseudofunctor.StrongTrans (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) where
  app T := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).map ((stackRound J data₀).hom.app T ≫ (counitFor J data₀).app T)
  naturality p := {
    hom := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).map₂ ((Pseudofunctor.StrongTrans.vcomp (stackRound J data₀).hom (stackRound J data₀).inv).naturality p).hom
    inv := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).map₂ ((Pseudofunctor.StrongTrans.vcomp (stackRound J data₀).hom (stackRound J data₀).inv).naturality p).inv
    hom_inv_id := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackRound J data₀).hom (stackRound J data₀).inv).naturality p).hom_inv_id
    inv_hom_id := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackRound J data₀).hom (stackRound J data₀).inv).naturality p).inv_hom_id }
  naturality_naturality m := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackRound J data₀).hom (stackRound J data₀).inv).naturality_naturality m)
  naturality_id T := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackRound J data₀).hom (stackRound J data₀).inv).naturality_id T)
  naturality_comp p q := congrArg InducedBicategory.Hom₂.hom ((Pseudofunctor.StrongTrans.vcomp (stackRound J data₀).hom (stackRound J data₀).inv).naturality_comp p q)

theorem rightApp (T : StackObjects J) :
    (rightTriangle J data₀).app T = (unitD J data₀).app ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).obj T) ≫ (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).map ((counitFor J data₀).app T) := rfl

def rightModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J))
      (Pseudofunctor.StrongTrans.homCategory (F := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (G := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)))
      (rightTriangle J data₀) (Pseudofunctor.StrongTrans.id (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := (rightTriangle J data₀)) (θ := (Pseudofunctor.StrongTrans.id (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J))) (fun T =>
    (forgetHom (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => A.IsStack J) T T).functor.mapIso (contraction J data₀ T)) ?_
  intro T U p
  exact congrArg InducedBicategory.Hom₂.hom ((stackRound J data₀).unit.inv.as.naturality p)

def leftUnitLeg : Pseudofunctor.StrongTrans (reflectD J data₀)
    (Pseudofunctor.comp (Pseudofunctor.comp (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (reflectD J data₀)) where
  app A := (reflectD J data₀).map ((unitD J data₀).app A)
  naturality p := StrongTransPostcomposition.naturalityIso (reflectD J data₀) (unitD J data₀) p
  naturality_naturality m :=
    StrongTransPostcomposition.naturality_naturality (reflectD J data₀) (unitD J data₀) m
  naturality_id A := by
    have h := StrongTransPostcomposition.naturality_id (reflectD J data₀) (unitD J data₀) A
    have t : ((Pseudofunctor.comp (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (reflectD J data₀)).mapId A).hom =
        ((reflectD J data₀).mapId A).hom := by
      change (reflectD J data₀).map₂ (𝟙 (𝟙 A)) ≫ ((reflectD J data₀).mapId A).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPostcomposition.naturality_comp (reflectD J data₀) (unitD J data₀) p q
    have t : ((Pseudofunctor.comp (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (reflectD J data₀)).mapComp p q).hom =
        ((reflectD J data₀).mapComp p q).hom := by
      change (reflectD J data₀).map₂ (𝟙 (p ≫ q)) ≫ ((reflectD J data₀).mapComp p q).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h

def leftCounitLeg : Pseudofunctor.StrongTrans
    (Pseudofunctor.comp (Pseudofunctor.comp (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (reflectD J data₀)) (reflectD J data₀) where
  app A := (counitFor J data₀).app ((reflectD J data₀).obj A)
  naturality p := (counitFor J data₀).naturality ((reflectD J data₀).map p)
  naturality_naturality m := (counitFor J data₀).naturality_naturality ((reflectD J data₀).map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id (reflectD J data₀) (counitFor J data₀) A
    have t : ((Pseudofunctor.comp (reflectD J data₀) (Pseudofunctor.id (StackObjects J))).mapId A).hom =
        ((reflectD J data₀).mapId A).hom := by
      change ((reflectD J data₀).mapId A).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapId_hom (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (reflectD J data₀) A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (reflectD J data₀) (counitFor J data₀) p q
    have t : ((Pseudofunctor.comp (reflectD J data₀) (Pseudofunctor.id (StackObjects J))).mapComp p q).hom =
        ((reflectD J data₀).mapComp p q).hom := by
      change ((reflectD J data₀).mapComp p q).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapComp_hom (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (reflectD J data₀) p q] at h
    exact h

def leftModelLeg : Pseudofunctor.StrongTrans
    (reflectD J data₀) (Pseudofunctor.comp (Pseudofunctor.comp (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (reflectD J data₀)) where
  app A := ((stackRound J data₀).hom).app ((reflectD J data₀).obj A)
  naturality p := ((stackRound J data₀).hom).naturality ((reflectD J data₀).map p)
  naturality_naturality m := ((stackRound J data₀).hom).naturality_naturality ((reflectD J data₀).map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id (reflectD J data₀) ((stackRound J data₀).hom) A
    have t : ((Pseudofunctor.comp (reflectD J data₀) (Pseudofunctor.id (StackObjects J))).mapId A).hom =
        ((reflectD J data₀).mapId A).hom := by
      change ((reflectD J data₀).mapId A).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapId_hom (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (reflectD J data₀) A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (reflectD J data₀) ((stackRound J data₀).hom) p q
    have t : ((Pseudofunctor.comp (reflectD J data₀) (Pseudofunctor.id (StackObjects J))).mapComp p q).hom =
        ((reflectD J data₀).mapComp p q).hom := by
      change ((reflectD J data₀).mapComp p q).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t, ← TripleComparison.mapComp_hom (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (reflectD J data₀) p q] at h
    exact h


variable {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}

def swapAt (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (leftModelLeg J data₀).app A ≅ (leftUnitLeg J data₀).app A := by
  let F := KUOS.Architecture.DependentOriginationEtaV53.comparison (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)
    data₀.out data₀.edge A ((reflectD J data₀).obj (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).obj A))
  letI : F.IsEquivalence := cmp J data₀ A _
  exact F.preimageIso ((unitD J data₀).naturality ((unitD J data₀).app A))

theorem swapImage (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (unitD J data₀).app A ◁ (swapAt J data₀ A).hom.hom = ((unitD J data₀).naturality ((unitD J data₀).app A)).hom := by
  let F := KUOS.Architecture.DependentOriginationEtaV53.comparison (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)
    data₀.out data₀.edge A ((reflectD J data₀).obj (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).obj A))
  letI : F.IsEquivalence := cmp J data₀ A _
  exact F.map_preimage (X := (leftModelLeg J data₀).app A) (Y := (leftUnitLeg J data₀).app A)
    ((unitD J data₀).naturality ((unitD J data₀).app A)).hom

theorem imagePair {D : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
    (p : A ⟶ B) (q : B ⟶ D) :
    (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).mapComp p q).hom = ((reflectD J data₀).mapComp p q).hom.hom ∧
    (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).mapComp p q).inv = ((reflectD J data₀).mapComp p q).inv.hom := by
  constructor
  · change ((reflectD J data₀).mapComp p q).hom.hom ≫ 𝟙 _ = _
    rw [Category.comp_id]
  · change 𝟙 _ ≫ ((reflectD J data₀).mapComp p q).inv.hom = _
    rw [Category.id_comp]

theorem swapNatural (p : A ⟶ B) :
    (reflectD J data₀).map p ◁ (swapAt J data₀ B).hom ≫ ((leftUnitLeg J data₀).naturality p).hom =
      ((leftModelLeg J data₀).naturality p).hom ≫ (swapAt J data₀ A).hom ▷ (reflectD J data₀).map (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).map p) := by
  let F := KUOS.Architecture.DependentOriginationEtaV53.comparison (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)
    data₀.out data₀.edge A ((reflectD J data₀).obj (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).obj B))
  letI : F.IsEquivalence := cmp J data₀ A _
  apply F.map_injective
  let q := ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).map p
  let d := (unitD J data₀).app A
  let e := (unitD J data₀).app B
  let s := (unitD J data₀).naturality p
  let r := ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).map q
  let k := (unitD J data₀).app (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).obj B)
  let l := ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).map e
  let i := (unitD J data₀).app (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).obj A)
  let j := ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).map d
  apply cancelOuter p d e q r s (swapAt J data₀ A).hom.hom (swapAt J data₀ B).hom.hom
    ((unitD J data₀).naturality q).hom (((leftUnitLeg J data₀).naturality p).hom.hom)
  have H := ((mixedAt (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (unitD J data₀) (Pseudofunctor.id _) ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (unitD J data₀)).hom.as.naturality p).symm
  change ((α_ p e k).inv ≫ (𝟙 _ ≫ s.hom ≫ 𝟙 _) ▷ k ≫ (α_ d q k).hom ≫
      d ◁ ((unitD J data₀).naturality q).hom ≫ (α_ d i r).inv) ≫ ((unitD J data₀).naturality d).hom ▷ r =
    p ◁ ((unitD J data₀).naturality e).hom ≫ (α_ p e l).inv ≫ s.hom ▷ l ≫ (α_ d q l).hom ≫
      d ◁ ((((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).mapComp p e).inv ≫ ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).map₂ s.hom ≫ (((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)).mapComp d q).hom) ≫
      (α_ d j r).inv at H
  rw [Category.id_comp,Category.comp_id,(imagePair J data₀ p e).2,(imagePair J data₀ d q).1] at H
  rw [swapImage,swapImage]
  exact H

def exchangeModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (reflectD J data₀) (Pseudofunctor.comp ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (reflectD J data₀)))
      (Pseudofunctor.StrongTrans.homCategory (F := (reflectD J data₀)) (G := (Pseudofunctor.comp ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) (reflectD J data₀))))
      (leftUnitLeg J data₀) (leftModelLeg J data₀) :=
  (Pseudofunctor.StrongTrans.isoMk (η := (leftModelLeg J data₀)) (θ := (leftUnitLeg J data₀))
    (swapAt J data₀) (fun p => swapNatural J data₀ p)).symm


def leftTriangle : Pseudofunctor.StrongTrans (reflectD J data₀) (reflectD J data₀) :=
  Pseudofunctor.StrongTrans.vcomp (leftUnitLeg J data₀) (leftCounitLeg J data₀)

theorem leftApp (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (leftTriangle J data₀).app A = (reflectD J data₀).map ((unitD J data₀).app A) ≫ (counitFor J data₀).app ((reflectD J data₀).obj A) := rfl

def modelModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (reflectD J data₀) (reflectD J data₀))
      (Pseudofunctor.StrongTrans.homCategory (F := (reflectD J data₀)) (G := (reflectD J data₀)))
      (Pseudofunctor.StrongTrans.vcomp (leftModelLeg J data₀) (leftCounitLeg J data₀)) (Pseudofunctor.StrongTrans.id (reflectD J data₀)) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := (Pseudofunctor.StrongTrans.vcomp (leftModelLeg J data₀) (leftCounitLeg J data₀))) (θ := (Pseudofunctor.StrongTrans.id (reflectD J data₀))) (fun A => contraction J data₀ ((reflectD J data₀).obj A)) ?_
  intro A B p
  exact (stackRound J data₀).unit.inv.as.naturality ((reflectD J data₀).map p)

def leftModification :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (reflectD J data₀) (reflectD J data₀))
      (Pseudofunctor.StrongTrans.homCategory (F := (reflectD J data₀)) (G := (reflectD J data₀)))
      (leftTriangle J data₀) (Pseudofunctor.StrongTrans.id (reflectD J data₀)) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := (reflectD J data₀)) (G := (reflectD J data₀))
  exact (Bicategory.postcomp (reflectD J data₀) (leftCounitLeg J data₀)).mapIso (exchangeModification J data₀) ≪≫
    modelModification J data₀


end Abstract
def leftTriangleIso := leftModification J (constructed J)
def rightTriangleIso := rightModification J (constructed J)
variable {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
theorem reflectionPreserves : NativeCocont (stackification J) := cocontD J (constructed J)

theorem generatorWeights : HasWeights (generators J (constructed J)) ∧
    admissible (generators J (constructed J)) J :=
  ⟨weightsD J (constructed J),directedAdm J (constructed J)⟩

theorem reflectionFixed (Z : StackObjects J) : InvertibleArrow ((η₀).app Z.val) :=
  fixedD J (constructed J) Z

theorem reflectedUnit (Z : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    InvertibleArrow ((L).map ((η₀).app Z)) := invertedD J (constructed J) Z

open KUOS.Architecture.DependentOriginationEtaV117 (mergeIff becomesInvertible directedIff historyIso)
open KUOS.Architecture.DependentOriginationEtaV124 (firstAt firstKernel secondAt secondBijective tip)

theorem imageDirected (p q : A ⟶ B) :
    Nonempty ((L).map p ⟶ (L).map q) ↔ Nonempty (p ≫ (η₀).app B ⟶ q ≫ (η₀).app B) :=
  directedIff J (constructed J).out (constructed J).edge (cmp J (constructed J)) p q

theorem imageIso (p q : A ⟶ B) :
    Nonempty ((L).map p ≅ (L).map q) ↔ Nonempty (p ≫ (η₀).app B ≅ q ≫ (η₀).app B) :=
  historyIso J (constructed J).out (constructed J).edge (cmp J (constructed J)) p q

theorem irreversible {p q : A ⟶ B} (m : p ⟶ q) :
    ¬ IsIso ((L).map₂ m) ↔ ¬ IsIso (m ▷ (η₀).app B) :=
  not_congr (becomesInvertible J (constructed J).out (constructed J).edge (cmp J (constructed J)) m)

def observe (B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (X : K) :=
  (((η₀).app B).app ⟨op X⟩).toFunctor

def localAgreement (B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (X : K)
    {a b : B.obj ⟨op X⟩} (m n : a ⟶ b) : Prop :=
  Presheaf.equalizerSieve (F := B.presheafHom a b)
    (show (B.presheafHom a b).obj (tip X) from (B.map (𝟙 X).op.toLoc).toFunctor.map m)
    ((B.map (𝟙 X).op.toLoc).toFunctor.map n) ∈ (J.over X) (tip X).unop

theorem observedKernel (B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (X : K)
    {a b : B.obj ⟨op X⟩} (m n : a ⟶ b) :
    (observe J B X).map m = (observe J B X).map n ↔ localAgreement J B X m n := by
  letI := globalPrestack J B
  let U := firstAt J B X
  let V := secondAt J (globalSystem J B) X
  change V.map (U.map m) = V.map (U.map n) ↔ _
  exact (show V.map (U.map m) = V.map (U.map n) ↔ U.map m = U.map n from
    ⟨fun h => (secondBijective J (globalSystem J B) (U.obj a) (U.obj b)).1 h, fun h => congrArg V.map h⟩).trans
    (firstKernel J B a b m n)

theorem orderVisible (B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) (X : K)
    {a : B.obj ⟨op X⟩} (m n : a ⟶ a) :
    (observe J B X).map m ≫ (observe J B X).map n ≠
      (observe J B X).map n ≫ (observe J B X).map m ↔
        ¬ localAgreement J B X (m ≫ n) (n ≫ m) := by
  rw [← Functor.map_comp,← Functor.map_comp]
  exact not_congr (observedKernel J B X _ _)

theorem prestackDetects (B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) [B.IsPrestack J]
    (X : K) {a b : B.obj ⟨op X⟩} (m : a ⟶ b) :
    IsIso ((observe J B X).map m) ↔ IsIso m := by
  letI := globalPrestack J B
  letI := firstFixed J B X
  let V := secondAt J (globalSystem J B) X
  let ff := KUOS.Architecture.DependentOriginationEtaV124.secondFullyFaithful J (globalSystem J B) X
  letI := ff.full
  letI := ff.faithful
  change IsIso (V.map ((firstAt J B X).map m)) ↔ _
  constructor
  · intro h
    letI : IsIso ((firstAt J B X ⋙ V).map m) := h
    exact isIso_of_reflects_iso m (firstAt J B X ⋙ V)
  · intro h
    infer_instance

theorem historyKernel {p q : A ⟶ B} (m n : p ⟶ q) :
    (L).map₂ m = (L).map₂ n ↔
    ∀ (X : K) (x : A.obj ⟨op X⟩), localAgreement J B X
      ((m.as.app ⟨op X⟩).toNatTrans.app x) ((n.as.app ⟨op X⟩).toNatTrans.app x) := by
  refine (mergeIff J (constructed J).out (constructed J).edge (cmp J (constructed J)) m n).trans ?_
  constructor
  · intro h X x
    apply (observedKernel J B X _ _).mp
    exact congrArg (fun z : p ≫ (η₀).app B ⟶ q ≫ (η₀).app B =>
      (z.as.app ⟨op X⟩).toNatTrans.app x) h
  · intro h
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro X
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    exact (observedKernel J B X.as.unop _ _).mpr (h X.as.unop x)

variable (E : Type w) [Bicategory.{u,u} E]
local notation "W₀" => stackDWhitehead J (constructed J) E

def generatorUnit := stackDUnit J (constructed J) E
def generatorCounit := stackDCounitEquiv J (constructed J) E
def generatorTriangles := triangles (W₀)
def generatorCoherence := stackDCoherent J (constructed J) E

theorem generatorLegs :
    (generatorUnit J E).hom = (generatorCoherence J E).datum.base.unit ∧
    (generatorCounit J E).hom = (generatorCoherence J E).datum.base.counit ∧
    (generatorCoherence J E).datum.triangulators.forward.contraction =
      (generatorTriangles J E).forwardTriangleModification ∧
    (generatorCoherence J E).datum.triangulators.reverse.contraction =
      (generatorTriangles J E).quasiInverseTriangleModification :=
  ⟨rfl,rfl,sameForward (W₀),sameReverse (W₀)⟩

theorem weightedImage (P : Pseudofunctor (StackObjects J) E) (h : NativeCocont P) :
    HasWeights (KUOS.Architecture.DependentOriginationEtaV52.diagram Kᵒᵖ |>.comp ((L).comp P)) :=
  KUOS.Architecture.DependentOriginationEtaV54.restrictedHasWeights _
    (compCocont _ P (reflectionPreserves J) h)

theorem extendsToStacks (D : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E)
    (ha : admissible D J) (hw : HasWeights D) :
    NativeCocont ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (KUOS.Architecture.DependentOriginationEtaV53.extension D hw)) :=
  restrictedCocont J E D ha hw

end Reflection

section Raw
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
local notation "D₀" => stackRawWhitehead W J (constructed J)
def rawUnit := stackRawUnit W J (constructed J)
def rawCounit := stackRawCounit W J (constructed J)
def rawTriangles := triangles (D₀)
def rawCoherence := stackRawCoherent W J (constructed J)

theorem rawLegs :
    (rawUnit W J).hom = (rawCoherence W J).datum.base.unit ∧
    (rawCounit W J).hom = (rawCoherence W J).datum.base.counit ∧
    (rawCoherence W J).datum.triangulators.forward.contraction =
      (rawTriangles W J).forwardTriangleModification ∧
    (rawCoherence W J).datum.triangulators.reverse.contraction =
      (rawTriangles W J).quasiInverseTriangleModification :=
  ⟨rfl,rfl,sameForward (D₀),sameReverse (D₀)⟩
end Raw


section Weights
open KUOS.Architecture.DependentOriginationEtaV53 (nerve extensionUnit weightedUniversal comparison)
variable {K : Type u} [Category.{u} K] {E : Type w} [Bicategory.{u,u} E]
  (D : Pseudofunctor (LocallyDiscrete Kᵒᵖ) E)

theorem allWeightsIff :
    HasWeights D ↔
      ∃ (P : Pseudofunctor (Pseudofunctor (LocallyDiscrete K) Cat.{u,u}) E)
        (u₀ : Pseudofunctor.StrongTrans (Pseudofunctor.id _) (P.comp (nerve D))),
        NativeCocont P ∧ ∀ A Y, (comparison (nerve D) P.obj u₀.app A Y).IsEquivalence := by
  constructor
  · intro h
    exact ⟨KUOS.Architecture.DependentOriginationEtaV53.extension D h, extensionUnit D h,
      KUOS.Architecture.DependentOriginationEtaV53.extensionCocont D h, weightedUniversal D h⟩
  · rintro ⟨P,u₀,_,h⟩ A
    exact ⟨P.obj A,u₀.app A,h A⟩

variable (P : Pseudofunctor (LocallyDiscrete K) Cat.{u,u})
  {M : Type v} [Bicategory.{u,u} M] (V : Pseudofunctor E M)
  (X : E) (c : P ⟶ targetLegs D X)

theorem reflectWeights (h : ∀ A B, (V.mapFunctor A B).IsEquivalence)
    (hc : NativePreserved D P V X c) : NativeUniversal D P X c :=
  fun Y => (localTestIff D P V X c h Y).mpr (hc (V.obj Y))

theorem preserveIffOutside (h : ∀ A B, (V.mapFunctor A B).IsEquivalence)
    (hc : NativeUniversal D P X c) :
    NativePreserved D P V X c ↔
    ∀ Y : M, (¬ ∃ A, V.obj A = Y) →
      (coneTest (D.comp V) P (V.obj X) (c ≫ nativeLegs D V X) Y).IsEquivalence := by
  constructor
  · exact fun t Y _ => t Y
  · intro t Y
    by_cases k : ∃ A, V.obj A = Y
    · obtain ⟨A,rfl⟩ := k
      exact (localTestIff D P V X c h A).mp (hc A)
    · exact t Y k

theorem transportWeights (h : HasWeights D) (hv : NativeCocont V) :
    HasWeights (D.comp V) := by
  intro A
  obtain ⟨Z,d,hd⟩ := h A
  exact ⟨V.obj Z,d ≫ nativeLegs D V Z,hv K D A Z d hd⟩
end Weights


section Rewriting
open KUOS.Architecture.DependentOriginationEtaV119
open KUOS.Architecture.DependentOriginationEtaV120
open KUOS.Architecture.DependentOriginationEtaV122
open KUOS.Architecture.DependentOriginationEtaV123

open KUOS.Architecture.DependentOriginationEtaV112
variable {X : Type u} {Q : Type w} {R : Q → Type v} {D : Type t}
  {step : ∀ q, X → R q → X → Prop} {g : X → D}
  {U V : Port.{u,w,v,t,l} step g} {p q r : U ⟶ V}
  {x y : Trail p q}
variable {a b c : Reduction x y}
inductive Redex : {x y : Trail p q} → {a b : Reduction x y} → {h i : Four a b} →
    Five h i → Five h i → Prop where
  | exchange {x y : Trail p q} {a b c : Reduction x y} {h i j : Four a b} {m n o : Four b c}
      (s : Five h i) (t : Five i j) (u : Five m n) (v : Five n o) :
      Redex (.context (.chain s t) (.chain u v)) (.chain (.context s u) (.context t v))
  | above {x y : Trail p q} {a b : Reduction x y} {h i j : Four a b}
      {s t : Five h i} (u : Five i j) (k : Redex s t) : Redex (.chain s u) (.chain t u)
  | lowerSlot {x y : Trail p q} {a b : Reduction x y} {h i j : Four a b}
      (s : Five h i) {u v : Five i j} (k : Redex u v) : Redex (.chain s u) (.chain s v)
  | left {x y : Trail p q} {a b c : Reduction x y} {h i : Four a b} {m n : Four b c}
      {s t : Five h i} (u : Five m n) (k : Redex s t) : Redex (.context s u) (.context t u)
  | right {x y : Trail p q} {a b c : Reduction x y} {h i : Four a b} {m n : Four b c}
      (s : Five h i) {u v : Five m n} (k : Redex u v) : Redex (.context s u) (.context s v)

variable {h i j : Four a b} {m n o : Four b c} {s t u v : Five h i}

inductive Serial : ℕ → Five h i → Five h i → Prop where
  | nil (s : Five h i) : Serial 0 s s
  | next {s t u : Five h i} {n : ℕ} (a : Serial n s t) (b : Redex t u) : Serial (n+1) s u

theorem atomRealized (r : Redex s t) : Nonempty (Six s t) := by
  induction r with
  | exchange a b c d => exact ⟨.exchange a b c d⟩
  | above z _ h => exact h.elim fun k => ⟨.vertical k (.unit z)⟩
  | lowerSlot z _ h => exact h.elim fun k => ⟨.vertical (.unit z) k⟩
  | left z _ h => exact h.elim fun k => ⟨.context k (.unit z)⟩
  | right z _ h => exact h.elim fun k => ⟨.context (.unit z) k⟩

theorem serialRealized {N : ℕ} (r : Serial N s t) : Nonempty (Six s t) := by
  induction r with
  | nil z => exact ⟨.unit z⟩
  | next _ b ih =>
    obtain ⟨k⟩ := ih
    obtain ⟨l⟩ := atomRealized b
    exact ⟨.chain k l⟩

theorem joinSerial {N M : ℕ} (k : Serial N s t) (l : Serial M t u) : Serial (N+M) s u := by
  induction l with
  | nil => exact k
  | next _ e ih => exact .next (ih k) e

theorem mapSerial {N : ℕ} {a' b' : Reduction x y} {h' i' : Four a' b'}
    (f : Five h i → Five h' i') (hf : ∀ {u v}, Redex u v → Redex (f u) (f v))
    (r : Serial N s t) : Serial N (f s) (f t) := by
  induction r with
  | nil => exact .nil _
  | next _ e ih => exact .next ih (hf e)

theorem serialize (k : Six s t) : Serial (lengthSix k) s t := by
  induction k with
  | unit => exact .nil _
  | exchange a b c d => exact .next (.nil _) (.exchange a b c d)
  | vertical k l ih jh =>
    exact joinSerial (mapSerial (fun z => Five.chain z _) (fun r => .above _ r) ih)
      (mapSerial (fun z => Five.chain _ z) (fun r => .lowerSlot _ r) jh)
  | context k l ih jh =>
    exact joinSerial (mapSerial (fun z => Five.context z _) (fun r => .left _ r) ih)
      (mapSerial (fun z => Five.context _ z) (fun r => .right _ r) jh)
  | chain k l ih jh => exact joinSerial ih jh

theorem sixIff : Nonempty (Six s t) ↔ Serial (forks t - forks s) s t := by
  constructor
  · rintro ⟨k⟩
    have h := balance k
    rw [show forks t - forks s = lengthSix k by omega]
    exact serialize k
  · exact serialRealized

theorem atomCount (e : Redex s t) : forks t = forks s + 1 := by
  induction e <;> simp only [forks] <;> omega

theorem pathCount {N : ℕ} (k : Serial N s t) : forks t = forks s + N := by
  induction k with
  | nil => rfl
  | next _ e ih =>
    have h := atomCount e
    omega

theorem stepCriterion : Nonempty (Six s t) ↔ s = t ∨
    ∃ z, Nonempty (Six s z) ∧ Redex z t ∧ forks z < forks t := by
  constructor
  · intro k
    have h := sixIff.mp k
    generalize forks t - forks s = N at h
    cases h with
    | nil => exact .inl rfl
    | next p e =>
      have h := atomCount e
      exact .inr ⟨_,serialRealized p,e,by omega⟩
  · rintro (rfl|⟨z,⟨p⟩,e,_⟩)
    · exact ⟨.unit _⟩
    · obtain ⟨q⟩ := atomRealized e
      exact ⟨.chain p q⟩


inductive Seven : {x y : Trail p q} → {a b : Reduction x y} → {h i : Four a b} → {s t : Five h i} → Six s t → Six s t → Type (max u w v t l) where
  | unit {x y : Trail p q} {a b : Reduction x y} {h i : Four a b} {s t : Five h i} (k : Six s t) : Seven k k
  | assoc {x y : Trail p q} {a b : Reduction x y} {h i : Four a b} {s t u v : Five h i} (k : Six s t) (l : Six t u) (r : Six u v) :
      Seven (.chain (.chain k l) r) (.chain k (.chain l r))
  | seq {x y : Trail p q} {a b : Reduction x y} {h i : Four a b} {s t : Five h i} {k l r : Six s t} (f : Seven k l) (g : Seven l r) : Seven k r
  | paste {x y : Trail p q} {a b : Reduction x y} {h i : Four a b} {s t u : Five h i} {k l : Six s t} {r w : Six t u}
      (f : Seven k l) (g : Seven r w) : Seven (.chain k r) (.chain l w)
  | rows {x y : Trail p q} {a b : Reduction x y} {h i j : Four a b}
      {s t u : Five h i} {v w z : Five i j} (k : Six s t) (l : Six t u) (r : Six v w) (p₀ : Six w z) :
      Seven (.vertical (.chain k l) (.chain r p₀)) (.chain (.vertical k r) (.vertical l p₀))
  | vertical {x y : Trail p q} {a b : Reduction x y} {h i j : Four a b}
      {s t : Five h i} {v w : Five i j} {k l : Six s t} {r z : Six v w}
      (f : Seven k l) (g : Seven r z) : Seven (.vertical k r) (.vertical l z)
  | columns {x y : Trail p q} {a b c : Reduction x y} {h i : Four a b} {m n : Four b c}
      {s t u : Five h i} {v w z : Five m n} (k : Six s t) (l : Six t u) (r : Six v w) (p₀ : Six w z) :
      Seven (.context (.chain k l) (.chain r p₀)) (.chain (.context k r) (.context l p₀))
  | context {x y : Trail p q} {a b c : Reduction x y} {h i : Four a b} {m n : Four b c}
      {s t : Five h i} {v w : Five m n} {k l : Six s t} {r z : Six v w}
      (f : Seven k l) (g : Seven r z) : Seven (.context k r) (.context l z)

def rankSix {a b : Reduction x y} {h i : Four a b} {s t : Five h i} : Six s t → ℕ
  | .unit _ => 0
  | .exchange _ _ _ _ => 1
  | .chain k l => 2 * rankSix k + rankSix l + 3
  | .vertical k l => rankSix k + rankSix l + 1
  | .context k l => rankSix k + rankSix l + 1

theorem sevenOrder {k l : Six s t} (f : Seven k l) : k = l ∨ rankSix l < rankSix k := by
  induction f with
  | unit => exact .inl rfl
  | assoc | rows | columns => right; simp only [rankSix]; omega
  | seq _ _ ih jh =>
    rcases ih with rfl|h
    · exact jh
    rcases jh with rfl|g
    · exact .inr h
    exact .inr (Nat.lt_trans g h)
  | paste _ _ ih jh | vertical _ _ ih jh | context _ _ ih jh =>
    rcases ih with rfl|h <;> rcases jh with rfl|g
    · exact .inl rfl
    all_goals right; simp only [rankSix]; omega

theorem sevenLength {k l : Six s t} (_f : Seven k l) : lengthSix k = lengthSix l :=
  fixedLength k l

theorem mutualSeven {k l : Six s t} :
    Nonempty (Seven k l) ∧ Nonempty (Seven l k) ↔ k = l := by
  constructor
  · rintro ⟨⟨f⟩,⟨g⟩⟩
    rcases sevenOrder f with h|h
    · exact h
    rcases sevenOrder g with e|e
    · exact e.symm
    omega
  · rintro rfl
    exact ⟨⟨.unit _⟩,⟨.unit _⟩⟩

theorem assocBlocked (k : Six s t) (l : Six t u) (r : Six u v) :
    ¬ Nonempty (Seven (.chain k (.chain l r)) (.chain (.chain k l) r)) := by
  intro e
  have h := congrArg rankSix (mutualSeven.mp ⟨⟨.assoc k l r⟩,e⟩)
  simp only [rankSix] at h
  omega

theorem rowBlocked {d e f : Five i j} (k : Six s t) (l : Six t u) (r : Six d e) (z : Six e f) :
    ¬ Nonempty (Seven (.chain (.vertical k r) (.vertical l z)) (.vertical (.chain k l) (.chain r z))) := by
  intro q
  have h := congrArg rankSix (mutualSeven.mp ⟨⟨.rows k l r z⟩,q⟩)
  simp only [rankSix] at h
  omega

theorem columnBlocked {d e f : Five m n} (k : Six s t) (l : Six t u) (r : Six d e) (z : Six e f) :
    ¬ Nonempty (Seven (.chain (.context k r) (.context l z)) (.context (.chain k l) (.chain r z))) := by
  intro q
  have h := congrArg rankSix (mutualSeven.mp ⟨⟨.columns k l r z⟩,q⟩)
  simp only [rankSix] at h
  omega
end Rewriting
end

#print axioms cancelOuter
#print axioms stackification
#print axioms stackEta
#print axioms stackCounit
#print axioms counitFor
#print axioms adjointHom
#print axioms contraction
#print axioms rightTriangle
#print axioms rightApp
#print axioms rightModification
#print axioms leftUnitLeg
#print axioms leftCounitLeg
#print axioms leftModelLeg
#print axioms swapAt
#print axioms swapImage
#print axioms imagePair
#print axioms swapNatural
#print axioms exchangeModification
#print axioms leftTriangle
#print axioms leftApp
#print axioms modelModification
#print axioms leftModification
#print axioms leftTriangleIso
#print axioms rightTriangleIso
#print axioms reflectionPreserves
#print axioms generatorWeights
#print axioms reflectionFixed
#print axioms reflectedUnit
#print axioms imageDirected
#print axioms imageIso
#print axioms irreversible
#print axioms observe
#print axioms localAgreement
#print axioms observedKernel
#print axioms orderVisible
#print axioms prestackDetects
#print axioms historyKernel
#print axioms generatorUnit
#print axioms generatorCounit
#print axioms generatorTriangles
#print axioms generatorCoherence
#print axioms generatorLegs
#print axioms weightedImage
#print axioms extendsToStacks
#print axioms rawUnit
#print axioms rawCounit
#print axioms rawTriangles
#print axioms rawCoherence
#print axioms rawLegs
#print axioms allWeightsIff
#print axioms reflectWeights
#print axioms preserveIffOutside
#print axioms transportWeights
#print axioms Redex
#print axioms Serial
#print axioms atomRealized
#print axioms serialRealized
#print axioms joinSerial
#print axioms mapSerial
#print axioms serialize
#print axioms sixIff
#print axioms atomCount
#print axioms pathCount
#print axioms stepCriterion
#print axioms Seven
#print axioms rankSix
#print axioms sevenOrder
#print axioms sevenLength
#print axioms mutualSeven
#print axioms assocBlocked
#print axioms rowBlocked
#print axioms columnBlocked
end KUOS.Architecture.DependentOriginationEtaV126
