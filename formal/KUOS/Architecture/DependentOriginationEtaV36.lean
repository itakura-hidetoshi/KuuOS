import KUOS.Architecture.DependentOriginationEtaV35

/-! Global unit and associativity modifications for stack reflection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV36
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
open KUOS.Architecture.DependentOriginationEtaV35
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleV5_55
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleModificationV5_56
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u v a b
variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

section General
universe w x y
variable {B : Type w} [Bicategory.{x,y} B] (F : Pseudofunctor B B)
variable (e : Pseudofunctor.StrongTrans F (Pseudofunctor.id B))

theorem expandSquare {X Y Z : B} (p : X ⟶ Y) (q : Y ⟶ Z) :
    (e.naturality (p ≫ q)).hom =
    (F.mapComp p q).hom ▷ e.app Z ≫
    (α_ (F.map p) (F.map q) (e.app Z)).hom ≫
    F.map p ◁ (e.naturality q).hom ≫
    (α_ (F.map p) (e.app Y) q).inv ≫
    (e.naturality p).hom ▷ q ≫ (α_ (e.app X) p q).hom := by
  have h := e.naturality_comp p q
  have t₁ : e.app X ◁ ((Pseudofunctor.id B).mapComp p q).hom = 𝟙 (e.app X ≫ (p ≫ q)) := by
    exact Bicategory.whiskerLeft_id (e.app X) (p ≫ q)
  rw [t₁] at h
  exact (Category.comp_id (e.naturality (p ≫ q)).hom).symm.trans h

theorem selfSquare {X Y : B} (p : X ⟶ Y) :
    F.map (F.map p) ◁ (e.naturality (e.app Y)).hom ≫
    (α_ (F.map (F.map p)) (e.app (F.obj Y)) (e.app Y)).inv ≫
    (e.naturality (F.map p)).hom ▷ e.app Y ≫
    (α_ (e.app (F.obj X)) (F.map p) (e.app Y)).hom ≫
    e.app (F.obj X) ◁ (e.naturality p).hom ≫
    (α_ (e.app (F.obj X)) (e.app X) p).inv =
    (α_ (F.map (F.map p)) (F.map (e.app Y)) (e.app Y)).inv ≫
    ((F.mapComp (F.map p) (e.app Y)).inv ≫
      F.map₂ (e.naturality p).hom ≫ (F.mapComp (e.app X) p).hom) ▷ e.app Y ≫
    (α_ (F.map (e.app X)) (F.map p) (e.app Y)).hom ≫
    F.map (e.app X) ◁ (e.naturality p).hom ≫
    (α_ (F.map (e.app X)) (e.app X) p).inv ≫
    (e.naturality (e.app X)).hom ▷ p := by
  have h : F.map₂ (e.naturality p).hom ▷ e.app Y ≫ (e.naturality (e.app X ≫ p)).hom =
      (e.naturality (F.map p ≫ e.app Y)).hom ≫ e.app (F.obj X) ◁ (e.naturality p).hom :=
    e.naturality_naturality (e.naturality p).hom
  rw [expandSquare F e (X := F.obj X) (Y := X) (Z := Y) (e.app X) p,
      expandSquare F e (X := F.obj X) (Y := F.obj Y) (Z := Y) (F.map p) (e.app Y)] at h
  let i := whiskerRightIso (F.mapComp (F.map p) (e.app Y)) (e.app Y)
  let j := α_ (F.map (F.map p)) (F.map (e.app Y)) (e.app Y)
  let k := α_ (e.app (F.obj X)) (e.app X) p
  have z := congrArg (fun t => j.inv ≫ i.inv ≫ t ≫ k.inv) h.symm
  dsimp only at z
  simp only [Category.assoc] at z
  have hi' : i.inv ≫ (F.mapComp (F.map p) (e.app Y)).hom ▷ e.app Y = 𝟙 _ := i.inv_hom_id
  erw [← Category.assoc i.inv, hi', Category.id_comp] at z
  simp only [Bicategory.comp_whiskerRight, Category.assoc]
  erw [j.inv_hom_id_assoc, k.hom_inv_id, Category.comp_id] at z
  exact z

end General

def innerLeg : Pseudofunctor.StrongTrans (endo.{u,v,a,b} J hi)
    ((endo J hi).comp (endo J hi)) where
  app A := (endo.{u,v,a,b} J hi).map ((unitInto.{u,v,a,b} J hi).app A)
  naturality p := StrongTransPostcomposition.naturalityIso (endo.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) p
  naturality_naturality m :=
    StrongTransPostcomposition.naturality_naturality (endo.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) m
  naturality_id A := by
    have h := StrongTransPostcomposition.naturality_id (endo.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) A
    have t : ((Pseudofunctor.comp (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) (endo.{u,v,a,b} J hi)).mapId A).hom =
        ((endo.{u,v,a,b} J hi).mapId A).hom := by
      change (endo.{u,v,a,b} J hi).map₂ (𝟙 (𝟙 A)) ≫ ((endo.{u,v,a,b} J hi).mapId A).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPostcomposition.naturality_comp (endo.{u,v,a,b} J hi) (unitInto.{u,v,a,b} J hi) p q
    have t : ((Pseudofunctor.comp (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) (endo.{u,v,a,b} J hi)).mapComp p q).hom =
        ((endo.{u,v,a,b} J hi).mapComp p q).hom := by
      change (endo.{u,v,a,b} J hi).map₂ (𝟙 (p ≫ q)) ≫ ((endo.{u,v,a,b} J hi).mapComp p q).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h

def exchangeGlobal :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (endo.{u,v,a,b} J hi) ((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)))
      (Pseudofunctor.StrongTrans.homCategory (F := (endo.{u,v,a,b} J hi)) (G := ((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi))))
      (innerLeg.{u,v,a,b} J hi) (expansion J hi) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := innerLeg.{u,v,a,b} J hi) (θ := expansion J hi)
    (diagonalExchange J) ?_
  intro A B p
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x i j
  change 𝟙 _ ≫ 𝟙 _ = ((𝟙 _ ≫ 𝟙 _) ≫ 𝟙 _ ≫ (𝟙 _ ≫ 𝟙 _)) ≫ (p.app X).toFunctor.map (𝟙 (x j))
  rw [(p.app X).toFunctor.map_id (x j)]
  simp only [Category.id_comp]

def globalOuter :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi))
      (Pseudofunctor.StrongTrans.homCategory (F := (endo.{u,v,a,b} J hi)) (G := (endo.{u,v,a,b} J hi)))
      (Pseudofunctor.StrongTrans.vcomp (expansion.{u,v,a,b} J hi) (multiply J hi)) (Pseudofunctor.StrongTrans.id (endo.{u,v,a,b} J hi)) :=
  (doubling.{u,v,a,b} J hi).unit.symm

def globalInner :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi))
      (Pseudofunctor.StrongTrans.homCategory (F := (endo.{u,v,a,b} J hi)) (G := (endo.{u,v,a,b} J hi)))
      (Pseudofunctor.StrongTrans.vcomp (innerLeg.{u,v,a,b} J hi) (multiply J hi)) (Pseudofunctor.StrongTrans.id (endo.{u,v,a,b} J hi)) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := (endo.{u,v,a,b} J hi)) (G := (endo.{u,v,a,b} J hi))
  exact (Bicategory.postcomp (endo.{u,v,a,b} J hi) (multiply J hi)).mapIso (exchangeGlobal J hi) ≪≫ globalOuter J hi

@[reducible]
def unitCategory : Category (Pseudofunctor.StrongTrans (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi)) :=
  Pseudofunctor.StrongTrans.homCategory (F := (endo.{u,v,a,b} J hi)) (G := (endo.{u,v,a,b} J hi))

@[reducible]
def productCategory : Category (Pseudofunctor.StrongTrans (((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)).comp (endo.{u,v,a,b} J hi)) (endo.{u,v,a,b} J hi)) :=
  Pseudofunctor.StrongTrans.homCategory (F := (((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)).comp (endo.{u,v,a,b} J hi))) (G := (endo.{u,v,a,b} J hi))

attribute [local instance] unitCategory productCategory

theorem innerComponent (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    (globalInner.{u,v,a,b} J hi).hom.as.app A = (innerUnit J hi A).hom := by
  have h : (doubling J hi).unit.inv.as.app A = (outerUnit J hi A).hom := by
    apply (cancel_epi (outerUnit J hi A).inv).mp
    rw [Iso.inv_hom_id]
    exact congrArg (fun m => (Pseudofunctor.StrongTrans.Hom.as m).app A)
      (doubling J hi).unit.hom_inv_id
  change (diagonalExchange J A).hom ▷ (multiply J hi).app A ≫
    (doubling J hi).unit.inv.as.app A = _
  exact congrArg (fun t => (diagonalExchange J A).hom ▷ (multiply J hi).app A ≫ t) h

def firstLeg := StrongTransPostcomposition.strongTrans (endo.{u,v,a,b} J hi) (multiply.{u,v,a,b} J hi)

def secondLeg : Pseudofunctor.StrongTrans (((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)).comp (endo.{u,v,a,b} J hi)) ((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)) where
  app A := (multiply J hi).app ((endo.{u,v,a,b} J hi).obj A)
  naturality p := (multiply J hi).naturality ((endo.{u,v,a,b} J hi).map p)
  naturality_naturality m := (multiply J hi).naturality_naturality ((endo.{u,v,a,b} J hi).map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id (endo.{u,v,a,b} J hi) (multiply J hi) A
    rw [← TripleComparison.mapId_hom (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi) A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (endo.{u,v,a,b} J hi) (multiply J hi) p q
    rw [← TripleComparison.mapComp_hom (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi) (endo.{u,v,a,b} J hi) p q] at h
    exact h

theorem multiplySquare {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}} (p : A ⟶ B) :
    ((multiply J hi).naturality p).hom =
      ((stackCounit J hi).naturality ((reflector J hi).map p)).hom.hom := by
  let L := (reflector.{u,v,a,b} J hi)
  let T := (endo.{u,v,a,b} J hi)
  let d := expansion.{u,v,a,b} J hi
  let r := multiply.{u,v,a,b} J hi
  let g := T.map p
  let f := T.map g
  letI := universal J (T.obj A) (T.obj B) (stackResult J B hi)
  apply (Bicategory.precomp (T.obj B) (diagonal J (T.obj A))).map_injective
  apply (cancel_mono (α_ (d.app A) (r.app A) g).inv).mp
  apply (cancel_epi (α_ (d.app A) f (r.app B)).hom).mp
  apply (cancel_epi (whiskerRightIso (d.naturality p) (r.app B)).hom).mp
  apply (cancel_epi (α_ g (d.app B) (r.app B)).inv).mp
  apply (cancel_epi (whiskerLeftIso g (outerUnit J hi B)).inv).mp
  have n := (doubling.{u,v,a,b} J hi).unit.hom.as.naturality p
  have m := congrArg InducedBicategory.Hom₂.hom
    ((stackEquivalence.{u,v,a,b} J hi).unit.hom.as.naturality (L.map p))
  exact n.trans m.symm

theorem firstSquare {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}} (p : A ⟶ B) :
    ((firstLeg J hi).naturality p).hom =
      (StrongTransPostcomposition.naturalityIso
        ((KUOS.Architecture.DependentOriginationEtaV32.inclusion J).comp (reflector J hi))
        (stackCounit J hi) ((reflector J hi).map p)).hom.hom := by
  change ((endo.{u,v,a,b} J hi).mapComp (((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)).map p) ((multiply J hi).app B)).inv ≫
    (endo.{u,v,a,b} J hi).map₂ ((multiply J hi).naturality p).hom ≫
    ((endo.{u,v,a,b} J hi).mapComp ((multiply J hi).app A) ((endo.{u,v,a,b} J hi).map p)).hom = _
  rw [multiplySquare]
  let L := (reflector.{u,v,a,b} J hi)
  let g := (endo.{u,v,a,b} J hi).map p
  let f := (endo.{u,v,a,b} J hi).map g
  let h := (multiply J hi).app A
  let k := (multiply J hi).app B
  let m := ((stackCounit J hi).naturality (L.map p)).hom.hom
  change (𝟙 _ ≫ (L.mapComp f k).inv.hom) ≫ (L.map₂ m).hom ≫ ((L.mapComp h g).hom.hom ≫ 𝟙 _) =
    ((L.mapComp f k).inv ≫ L.map₂ (𝟙 (f ≫ k))).hom ≫ (L.map₂ m).hom ≫
      (L.map₂ (𝟙 (h ≫ g)) ≫ (L.mapComp h g).hom).hom
  rw [PrelaxFunctor.map₂_id, PrelaxFunctor.map₂_id, Category.comp_id, Category.id_comp]
  simp only [Category.id_comp, Category.comp_id]

def globalAssociativity :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)).comp (endo.{u,v,a,b} J hi)) (endo.{u,v,a,b} J hi))
      (Pseudofunctor.StrongTrans.homCategory (F := (((endo.{u,v,a,b} J hi).comp (endo.{u,v,a,b} J hi)).comp (endo.{u,v,a,b} J hi))) (G := (endo.{u,v,a,b} J hi)))
      (Pseudofunctor.StrongTrans.vcomp (firstLeg.{u,v,a,b} J hi) (multiply J hi)) (Pseudofunctor.StrongTrans.vcomp (secondLeg.{u,v,a,b} J hi) (multiply J hi)) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := Pseudofunctor.StrongTrans.vcomp (firstLeg.{u,v,a,b} J hi) (multiply J hi)) (θ := Pseudofunctor.StrongTrans.vcomp (secondLeg.{u,v,a,b} J hi) (multiply J hi))
    (associativity J hi) ?_
  intro A B p
  let L := (reflector.{u,v,a,b} J hi)
  let R := KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J
  have h := congrArg InducedBicategory.Hom₂.hom
    (selfSquare (R.comp L) (stackCounit J hi) (L.map p))
  change _ ◁ _ ≫ ((α_ _ _ _).inv ≫ ((multiply J hi).naturality ((endo.{u,v,a,b} J hi).map p)).hom ▷ _ ≫
    (α_ _ _ _).hom ≫ _ ◁ ((multiply J hi).naturality p).hom ≫ (α_ _ _ _).inv) =
    ((α_ _ _ _).inv ≫ ((firstLeg J hi).naturality p).hom ▷ _ ≫
    (α_ _ _ _).hom ≫ _ ◁ ((multiply J hi).naturality p).hom ≫ (α_ _ _ _).inv) ≫ _
  rw [firstSquare, multiplySquare, multiplySquare]
  simp only [Category.assoc]
  exact h

theorem associativityComponent (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    (globalAssociativity.{u,v,a,b} J hi).hom.as.app A = (associativity J hi A).hom := rfl

end
#print axioms expandSquare
#print axioms selfSquare
#print axioms innerLeg
#print axioms exchangeGlobal
#print axioms globalOuter
#print axioms globalInner
#print axioms unitCategory
#print axioms productCategory
#print axioms innerComponent
#print axioms firstLeg
#print axioms secondLeg
#print axioms multiplySquare
#print axioms firstSquare
#print axioms globalAssociativity
#print axioms associativityComponent
end KUOS.Architecture.DependentOriginationEtaV36
