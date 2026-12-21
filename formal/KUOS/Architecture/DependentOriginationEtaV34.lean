import KUOS.Architecture.DependentOriginationEtaV33
import KUOS.Architecture.DependentOriginationEtaV26

/-! Stackification swallowtails for the actual triangles, without a Whitehead hypothesis.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV34
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.DependentOriginationExactLiftableActualLiftBiadjunctionTriangulatorsV5_58.Generic
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 3000000
noncomputable section
universe u v a b
variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

def triL : FunctorBicategoryTriangulator (reflector.{u,v,a,b} J hi) :=
  ⟨leftTriangle J hi, leftModification J hi⟩

def triR : FunctorBicategoryTriangulator (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) :=
  ⟨rightTriangle J hi, rightModification J hi⟩

def sf := StrongTransPostcomposition.triangulator (reflector.{u,v,a,b} J hi) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (triL J hi)
def sr := StrongTransPrecomposition.triangulator (reflector.{u,v,a,b} J hi) (triR J hi)
def tf := StrongTransPrecomposition.triangulator (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (triL J hi)
def tr := StrongTransPostcomposition.triangulator (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J) (reflector.{u,v,a,b} J hi) (triR J hi)

@[reducible]
def sourceCategory : Category (Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J))) :=
  Pseudofunctor.StrongTrans.homCategory (F := Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) (G := (reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J))

@[reducible]
def targetCategory : Category (Pseudofunctor.StrongTrans ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)) (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)))) :=
  Pseudofunctor.StrongTrans.homCategory (F := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)) (G := Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)))

attribute [local instance] sourceCategory targetCategory

def forwardPaste :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)))
      (Pseudofunctor.StrongTrans.homCategory (F := (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}))) (G := ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J))))
      (Pseudofunctor.StrongTrans.vcomp (unitInto.{u,v,a,b} J hi) (sf.{u,v,a,b} J hi).triangle) (Pseudofunctor.StrongTrans.vcomp (unitInto.{u,v,a,b} J hi) (sr.{u,v,a,b} J hi).triangle) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J))) (G := ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)))
  let u : Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) ⟶ ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) := (unitInto.{u,v,a,b} J hi)
  exact (Bicategory.precomp ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)) u).mapIso ((sf.{u,v,a,b} J hi).contraction ≪≫ (sr.{u,v,a,b} J hi).contraction.symm)

def reversePaste :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)) (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val))))
      (Pseudofunctor.StrongTrans.homCategory (F := ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi))) (G := (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)))))
      (Pseudofunctor.StrongTrans.vcomp (tf.{u,v,a,b} J hi).triangle (stackCounit.{u,v,a,b} J hi)) (Pseudofunctor.StrongTrans.vcomp (tr.{u,v,a,b} J hi).triangle (stackCounit.{u,v,a,b} J hi)) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi))) (G := ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)))
  exact whiskerRightIso ((tf.{u,v,a,b} J hi).contraction ≪≫ (tr.{u,v,a,b} J hi).contraction.symm) (stackCounit.{u,v,a,b} J hi)

def forwardCell (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    (Pseudofunctor.StrongTrans.vcomp (unitInto.{u,v,a,b} J hi) (sf.{u,v,a,b} J hi).triangle).app A ≅
      (Pseudofunctor.StrongTrans.vcomp (unitInto.{u,v,a,b} J hi) (sr.{u,v,a,b} J hi).triangle).app A := by
  let u := (unitInto.{u,v,a,b} J hi).app A
  let h := (stackCounit.{u,v,a,b} J hi).app ((reflector.{u,v,a,b} J hi).obj A)
  let R := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)
  exact whiskerLeftIso u (R.mapComp ((reflector.{u,v,a,b} J hi).map u) h) ≪≫
    (α_ u (R.map ((reflector.{u,v,a,b} J hi).map u)) (R.map h)).symm ≪≫
    whiskerRightIso ((unitInto.{u,v,a,b} J hi).naturality u).symm (R.map h) ≪≫
    (α_ u ((unitInto.{u,v,a,b} J hi).app (R.obj ((reflector.{u,v,a,b} J hi).obj A))) (R.map h))

def reverseCell (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) :
    (Pseudofunctor.StrongTrans.vcomp (tf.{u,v,a,b} J hi).triangle (stackCounit.{u,v,a,b} J hi)).app T ≅
      (Pseudofunctor.StrongTrans.vcomp (tr.{u,v,a,b} J hi).triangle (stackCounit.{u,v,a,b} J hi)).app T := by
  let u := (unitInto.{u,v,a,b} J hi).app ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).obj T)
  let h := (stackCounit.{u,v,a,b} J hi).app T
  let g := (reflector.{u,v,a,b} J hi).map u
  exact (α_ g ((stackCounit.{u,v,a,b} J hi).app ((reflector.{u,v,a,b} J hi).obj ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).obj T))) h) ≪≫
    whiskerLeftIso g ((stackCounit.{u,v,a,b} J hi).naturality h).symm ≪≫
    (α_ g (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)).map h) h).symm ≪≫
    whiskerRightIso ((reflector.{u,v,a,b} J hi).mapComp u ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).map h)).symm h

def fibre {T U : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)} {p q : T ⟶ U} (e : p ≅ q) (X : LocallyDiscrete Kᵒᵖ)
    (x : T.val.obj X) : (p.hom.app X).toFunctor.obj x ≅ (q.hom.app X).toFunctor.obj x where
  hom := (e.hom.hom.as.app X).toNatTrans.app x
  inv := (e.inv.hom.as.app X).toNatTrans.app x
  hom_inv_id := congrArg (fun m : p ⟶ p => (m.hom.as.app X).toNatTrans.app x) e.hom_inv_id
  inv_hom_id := congrArg (fun m : q ⟶ q => (m.hom.as.app X).toNatTrans.app x) e.inv_hom_id

theorem forwardPoint (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) :
    (forwardCell J hi A).hom = (forwardPaste J hi).hom.as.app A := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  let T := (reflector.{u,v,a,b} J hi).obj A
  let y := ((diagonal J A).app X).toFunctor.obj x
  let d := fibre J (contraction J hi T) X y
  let H := (((stackCounit.{u,v,a,b} J hi).app T).hom.app X).toFunctor
  let z := ((diagonal J T.val).app X).toFunctor.obj y
  change 𝟙 _ ≫ 𝟙 _ ≫ H.map (𝟙 z) ≫ 𝟙 _ =
    ((H.map (𝟙 z) ≫ d.hom) ≫ 𝟙 _) ≫ d.inv
  rw [H.map_id z]
  simp only [Category.id_comp, Category.comp_id, Iso.hom_inv_id]

/-- Naturality of the inverse contraction on a diagonal object. -/
theorem diagonalLaw (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) (X : LocallyDiscrete Kᵒᵖ) (y : T.val.obj X) :
    let D := ((diagonal J T.val).app X).toFunctor
    let H := (((stackCounit.{u,v,a,b} J hi).app T).hom.app X).toFunctor
    let d := fibre J (contraction J hi T) X y
    H.map (D.map d.inv) = (fibre J (contraction J hi T) X (H.obj (D.obj y))).inv := by
  intro D H d
  apply (cancel_epi d.inv).mp
  exact (((contraction J hi T).inv.hom.as.app X).toNatTrans.naturality d.inv).symm

theorem reversePoint (T : InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)) :
    (reverseCell J hi T).hom = (reversePaste J hi).hom.as.app T := by
  apply InducedBicategory.hom₂_ext
  letI := universal J T.val T.val T.property
  apply (Bicategory.precomp T.val (diagonal J T.val)).map_injective
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  let S := (reflector.{u,v,a,b} J hi).obj T.val
  let D := ((diagonal J T.val).app X).toFunctor
  let x := D.obj y
  let z := ((diagonal J S.val).app X).toFunctor.obj x
  let H := (((stackCounit.{u,v,a,b} J hi).app T).hom.app X).toFunctor
  let G := (((stackCounit.{u,v,a,b} J hi).app S).hom.app X).toFunctor
  let c := fibre J (contraction J hi S) X x
  let d := fibre J (contraction J hi T) X y
  let e := fibre J ((stackCounit.{u,v,a,b} J hi).naturality ((stackCounit.{u,v,a,b} J hi).app T)) X z
  have n := congrArg (fun m => ((InducedBicategory.Hom₂.hom m).as.app X).toNatTrans.app x)
    ((stackEquivalence.{u,v,a,b} J hi).unit.inv.as.naturality ((stackCounit.{u,v,a,b} J hi).app T))
  change (fibre J (contraction J hi T) X (H.obj x)).hom ≫ (𝟙 _ ≫ 𝟙 _) =
    (𝟙 _ ≫ H.map (𝟙 (D.obj (H.obj x))) ≫ 𝟙 _ ≫ e.hom ≫ 𝟙 _) ≫ H.map c.hom at n
  rw [H.map_id (D.obj (H.obj x))] at n
  simp only [Category.id_comp, Category.comp_id] at n
  change 𝟙 _ ≫ e.inv ≫ 𝟙 _ ≫ H.map (𝟙 (D.obj (H.obj x))) =
    H.map ((G.map (𝟙 z) ≫ c.hom) ≫ 𝟙 _ ≫ D.map d.inv)
  rw [G.map_id z, H.map_id (D.obj (H.obj x))]
  simp only [Category.id_comp]
  refine (Category.comp_id e.inv).trans ?_
  rw [H.map_comp]
  rw [diagonalLaw J hi T X y]
  apply (cancel_epi e.hom).mp
  let t := fibre J (contraction J hi T) X (H.obj x)
  exact e.hom_inv_id.trans (t.hom_inv_id.symm.trans
    ((congrArg (fun k => k ≫ t.inv) n).trans (Category.assoc e.hom (H.map c.hom) t.inv)))

def forwardInterchanger :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})) ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J)))
      (Pseudofunctor.StrongTrans.homCategory (F := (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}))) (G := ((reflector.{u,v,a,b} J hi).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J))))
      (Pseudofunctor.StrongTrans.vcomp (unitInto.{u,v,a,b} J hi) (sf.{u,v,a,b} J hi).triangle) (Pseudofunctor.StrongTrans.vcomp (unitInto.{u,v,a,b} J hi) (sr.{u,v,a,b} J hi).triangle) :=
  Pseudofunctor.StrongTrans.isoMk (η := (Pseudofunctor.StrongTrans.vcomp (unitInto.{u,v,a,b} J hi) (sf.{u,v,a,b} J hi).triangle)) (θ := (Pseudofunctor.StrongTrans.vcomp (unitInto.{u,v,a,b} J hi) (sr.{u,v,a,b} J hi).triangle))
    (forwardCell J hi) (by
      intro A B p
      have h := (forwardPaste.{u,v,a,b} J hi).hom.as.naturality p
      rw [← forwardPoint J hi B, ← forwardPoint J hi A] at h
      exact h)

theorem forwardSwallowtail :
    forwardInterchanger.{u,v,a,b} J hi = forwardPaste J hi := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro A
  exact forwardPoint J hi A

def reverseInterchanger :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi)) (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val))))
      (Pseudofunctor.StrongTrans.homCategory (F := ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J).comp (reflector.{u,v,a,b} J hi))) (G := (Pseudofunctor.id (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b} => A.IsStack J) => x.val)))))
      (Pseudofunctor.StrongTrans.vcomp (tf.{u,v,a,b} J hi).triangle (stackCounit.{u,v,a,b} J hi)) (Pseudofunctor.StrongTrans.vcomp (tr.{u,v,a,b} J hi).triangle (stackCounit.{u,v,a,b} J hi)) :=
  Pseudofunctor.StrongTrans.isoMk (η := (Pseudofunctor.StrongTrans.vcomp (tf.{u,v,a,b} J hi).triangle (stackCounit.{u,v,a,b} J hi))) (θ := (Pseudofunctor.StrongTrans.vcomp (tr.{u,v,a,b} J hi).triangle (stackCounit.{u,v,a,b} J hi)))
    (reverseCell J hi) (by
      intro A B p
      have h := (reversePaste.{u,v,a,b} J hi).hom.as.naturality p
      rw [← reversePoint J hi B, ← reversePoint J hi A] at h
      exact h)

theorem reverseSwallowtail :
    reverseInterchanger.{u,v,a,b} J hi = reversePaste J hi := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro A
  exact reversePoint J hi A

end
#print axioms triL
#print axioms triR
#print axioms sf
#print axioms sr
#print axioms tf
#print axioms tr
#print axioms sourceCategory
#print axioms targetCategory
#print axioms forwardPaste
#print axioms reversePaste
#print axioms forwardCell
#print axioms reverseCell
#print axioms fibre
#print axioms forwardPoint
#print axioms diagonalLaw
#print axioms reversePoint
#print axioms forwardInterchanger
#print axioms forwardSwallowtail
#print axioms reverseInterchanger
#print axioms reverseSwallowtail
end KUOS.Architecture.DependentOriginationEtaV34
