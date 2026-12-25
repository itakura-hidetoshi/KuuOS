import KUOS.Architecture.DependentOriginationEtaV126

/-! Coherence of arbitrary site reflection, weighted cones and directed paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV127
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationExactLiftableActualLiftBiadjunctionTriangulatorsV5_58.Generic
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleV5_55
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleModificationV5_56
open KUOS.DependentOriginationStrongTransPostcompositionVcompComparisonV5_71.Generic
open Opposite
open KUOS.Architecture.DependentOriginationEtaV22 (forgetHom)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (Arrows reflectD unitD stackRound)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV126
open KUOS.Architecture.DependentOriginationEtaV36 (selfSquare)
open KUOS.Architecture.DependentOriginationEtaV37 (unitSquare)
open KUOS.Architecture.DependentOriginationEtaV39 (MonadData IdempotentPseudomonad)

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u v w t l
section Coherence
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K) (data₀ : Arrows J)

def triL : FunctorBicategoryTriangulator (reflectD J data₀) :=
  ⟨leftTriangle J data₀, leftModification J data₀⟩

def triR : FunctorBicategoryTriangulator (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) :=
  ⟨rightTriangle J data₀, rightModification J data₀⟩

def sf := StrongTransPostcomposition.triangulator (reflectD J data₀) (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (triL J data₀)
def sr := StrongTransPrecomposition.triangulator (reflectD J data₀) (triR J data₀)
def tf := StrongTransPrecomposition.triangulator (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (triL J data₀)
def tr := StrongTransPostcomposition.triangulator (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J) (reflectD J data₀) (triR J data₀)

@[reducible]
def sourceCategory : Category (Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J))) :=
  Pseudofunctor.StrongTrans.homCategory (F := Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (G := (reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J))

@[reducible]
def targetCategory : Category (Pseudofunctor.StrongTrans ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀)) (Pseudofunctor.id (StackObjects J))) :=
  Pseudofunctor.StrongTrans.homCategory (F := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀)) (G := Pseudofunctor.id (StackObjects J))

attribute [local instance] sourceCategory targetCategory

def forwardPaste :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)))
      (Pseudofunctor.StrongTrans.homCategory (F := (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))) (G := ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J))))
      (Pseudofunctor.StrongTrans.vcomp (unitD J data₀) (sf J data₀).triangle) (Pseudofunctor.StrongTrans.vcomp (unitD J data₀) (sr J data₀).triangle) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J))) (G := ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)))
  let u : Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) ⟶ ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) := (unitD J data₀)
  exact (Bicategory.precomp ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)) u).mapIso ((sf J data₀).contraction ≪≫ (sr J data₀).contraction.symm)

def reversePaste :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀)) (Pseudofunctor.id (StackObjects J)))
      (Pseudofunctor.StrongTrans.homCategory (F := ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀))) (G := (Pseudofunctor.id (StackObjects J))))
      (Pseudofunctor.StrongTrans.vcomp (tf J data₀).triangle (counitFor J data₀)) (Pseudofunctor.StrongTrans.vcomp (tr J data₀).triangle (counitFor J data₀)) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀))) (G := ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀)))
  exact whiskerRightIso ((tf J data₀).contraction ≪≫ (tr J data₀).contraction.symm) (counitFor J data₀)

def forwardCell (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (Pseudofunctor.StrongTrans.vcomp (unitD J data₀) (sf J data₀).triangle).app A ≅
      (Pseudofunctor.StrongTrans.vcomp (unitD J data₀) (sr J data₀).triangle).app A := by
  let u := (unitD J data₀).app A
  let h := (counitFor J data₀).app ((reflectD J data₀).obj A)
  let R := (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)
  exact whiskerLeftIso u (R.mapComp ((reflectD J data₀).map u) h) ≪≫
    (α_ u (R.map ((reflectD J data₀).map u)) (R.map h)).symm ≪≫
    whiskerRightIso ((unitD J data₀).naturality u).symm (R.map h) ≪≫
    (α_ u ((unitD J data₀).app (R.obj ((reflectD J data₀).obj A))) (R.map h))

def reverseCell (T : StackObjects J) :
    (Pseudofunctor.StrongTrans.vcomp (tf J data₀).triangle (counitFor J data₀)).app T ≅
      (Pseudofunctor.StrongTrans.vcomp (tr J data₀).triangle (counitFor J data₀)).app T := by
  let u := (unitD J data₀).app ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).obj T)
  let h := (counitFor J data₀).app T
  let g := (reflectD J data₀).map u
  exact (α_ g ((counitFor J data₀).app ((reflectD J data₀).obj ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).obj T))) h) ≪≫
    whiskerLeftIso g ((counitFor J data₀).naturality h).symm ≪≫
    (α_ g (((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀)).map h) h).symm ≪≫
    whiskerRightIso ((reflectD J data₀).mapComp u ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).map h)).symm h

def fibre {T U : StackObjects J} {p q : T ⟶ U} (e : p ≅ q) (X : LocallyDiscrete Kᵒᵖ)
    (x : T.val.obj X) : (p.hom.app X).toFunctor.obj x ≅ (q.hom.app X).toFunctor.obj x where
  hom := (e.hom.hom.as.app X).toNatTrans.app x
  inv := (e.inv.hom.as.app X).toNatTrans.app x
  hom_inv_id := congrArg (fun m : p ⟶ p => (m.hom.as.app X).toNatTrans.app x) e.hom_inv_id
  inv_hom_id := congrArg (fun m : q ⟶ q => (m.hom.as.app X).toNatTrans.app x) e.inv_hom_id

theorem swapInverse (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    ((unitD J data₀).naturality (data₀.edge A)).inv =
      data₀.edge A ◁ (swapAt J data₀ A).inv.hom := by
  apply (cancel_epi ((unitD J data₀).naturality (data₀.edge A)).hom).mp
  rw [Iso.hom_inv_id]
  have h := swapImage J data₀ A
  change data₀.edge A ◁ _ = ((unitD J data₀).naturality (data₀.edge A)).hom at h
  rw [← h, ← Bicategory.whiskerLeft_comp]
  have t := congrArg InducedBicategory.Hom₂.hom (swapAt J data₀ A).hom_inv_id
  exact ((congrArg (fun z => data₀.edge A ◁ z) t).trans (Bicategory.whiskerLeft_id _ _)).symm

theorem forwardPoint (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (forwardCell J data₀ A).hom = (forwardPaste J data₀).hom.as.app A := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  let T := (reflectD J data₀).obj A
  let y := ((data₀.edge A).app X).toFunctor.obj x
  let d := fibre J (contraction J data₀ T) X y
  let H := (((counitFor J data₀).app T).hom.app X).toFunctor
  let z := fibre J (swapAt J data₀ A) X y
  let a := (((unitD J data₀).naturality (data₀.edge A)).inv.as.app X).toNatTrans.app x
  have t : a = z.inv := congrArg (fun m => (m.as.app X).toNatTrans.app x) (swapInverse J data₀ A)
  change 𝟙 _ ≫ 𝟙 _ ≫ H.map a ≫ 𝟙 _ =
    ((H.map z.inv ≫ d.hom) ≫ 𝟙 _) ≫ d.inv
  rw [t]
  simp only [Category.assoc, Category.id_comp, Category.comp_id, Iso.hom_inv_id]

/-- Naturality of the inverse contraction on a diagonal object. -/
theorem diagonalLaw (T : StackObjects J) (X : LocallyDiscrete Kᵒᵖ) (y : T.val.obj X) :
    let D := ((data₀.edge T.val).app X).toFunctor
    let H := (((counitFor J data₀).app T).hom.app X).toFunctor
    let d := fibre J (contraction J data₀ T) X y
    H.map (D.map d.inv) = (fibre J (contraction J data₀ T) X (H.obj (D.obj y))).inv := by
  intro D H d
  apply (cancel_epi d.inv).mp
  exact (((contraction J data₀ T).inv.hom.as.app X).toNatTrans.naturality d.inv).symm

theorem reversePoint (T : StackObjects J) :
    (reverseCell J data₀ T).hom = (reversePaste J data₀).hom.as.app T := by
  apply InducedBicategory.hom₂_ext
  letI := data₀.test T.val T
  apply (Bicategory.precomp T.val (data₀.edge T.val)).map_injective
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  let S := (reflectD J data₀).obj T.val
  let D := ((data₀.edge T.val).app X).toFunctor
  let x := D.obj y
  let z := ((data₀.edge S.val).app X).toFunctor.obj x
  let H := (((counitFor J data₀).app T).hom.app X).toFunctor
  let G := (((counitFor J data₀).app S).hom.app X).toFunctor
  let c := fibre J (contraction J data₀ S) X x
  let d := fibre J (contraction J data₀ T) X y
  let e := fibre J ((counitFor J data₀).naturality ((counitFor J data₀).app T)) X z
  have n := congrArg (fun m => ((InducedBicategory.Hom₂.hom m).as.app X).toNatTrans.app x)
    ((stackRound J data₀).unit.inv.as.naturality ((counitFor J data₀).app T))
  let a := fibre J (swapAt J data₀ T.val) X x
  let L := reflectD J data₀
  let η := unitD J data₀
  let u := data₀.edge T.val
  let h := (counitFor J data₀).app T
  let M := ((L.map h.hom).hom.app X).toFunctor
  let b := ((η.naturality h.hom).hom.as.app X).toNatTrans.app x
  let e' := fibre J ((counitFor J data₀).naturality h) X (((L.map u).hom.app X).toFunctor.obj x)
  let C := fibre J (L.mapComp u h.hom) X x
  let I := fibre J (L.mapId T.val) X x
  let P := ((L.map₂ (contraction J data₀ T).inv.hom).hom.as.app X).toNatTrans.app x
  let t := fibre J (contraction J data₀ T) X (H.obj x)
  change t.hom ≫ (𝟙 _ ≫ 𝟙 _) =
    (𝟙 _ ≫ H.map b ≫ 𝟙 _ ≫ e.hom ≫ 𝟙 _) ≫ H.map c.hom at n
  simp only [Category.id_comp, Category.comp_id, Category.assoc] at n
  have r : H.map (G.map a.hom) ≫ e'.inv = e.inv ≫ H.map (M.map a.hom) :=
    ((((counitFor J data₀).naturality h).inv.hom.as.app X).toNatTrans.naturality a.hom)
  let f := ((η.naturality (u ≫ h.hom)).hom.as.app X).toNatTrans.app y
  let g := ((η.naturality (𝟙 T.val)).hom.as.app X).toNatTrans.app y
  have ac := congrArg (fun z => (z.as.app X).toNatTrans.app y) (η.naturality_comp u h.hom)
  have ia := congrArg (fun z => (z.as.app X).toNatTrans.app y) (η.naturality_id T.val)
  have na := congrArg (fun z => (z.as.app X).toNatTrans.app y)
    (η.naturality_naturality (contraction J data₀ T).inv.hom)
  have sw := congrArg (fun z => (z.as.app X).toNatTrans.app y) (swapImage J data₀ T.val)
  let a' := ((η.naturality u).hom.as.app X).toNatTrans.app y
  change a.hom = a' at sw
  change f ≫ (C.hom ≫ 𝟙 _) =
    D.map (𝟙 _) ≫ 𝟙 _ ≫ b ≫ 𝟙 _ ≫ M.map a' ≫ 𝟙 _ at ac
  change g ≫ (I.hom ≫ 𝟙 _) = D.map (𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _ at ia
  change D.map d.inv ≫ f = g ≫ P at na
  simp only [Functor.map_id,Category.id_comp,Category.comp_id,← sw] at ac ia
  have gg : g = I.inv := by rw [← cancel_mono I.hom,ia,Iso.inv_hom_id]
  have k : D.map d.inv ≫ b ≫ M.map a.hom ≫ C.inv = I.inv ≫ P := by
    rw [← Category.assoc b,← ac,Category.assoc,Iso.hom_inv_id,Category.comp_id,na,gg]
  change 𝟙 _ ≫ e'.inv ≫ 𝟙 _ ≫ H.map C.inv =
    H.map ((G.map a.inv ≫ c.hom) ≫ I.inv ≫ P)
  simp only [Category.id_comp,Category.assoc]
  apply (cancel_epi (H.map (G.map a.hom))).mp
  rw [← Category.assoc,r,Category.assoc,← H.map_comp (G.map a.hom),← Category.assoc,
      ← G.map_comp,Iso.hom_inv_id,G.map_id,Category.id_comp]
  apply (cancel_epi e.hom).mp
  rw [Iso.hom_inv_id_assoc]
  apply (cancel_epi (H.map b)).mp
  rw [H.map_comp c.hom,← Category.assoc e.hom,← Category.assoc,← Category.assoc,Category.assoc (H.map b) e.hom,← n]
  apply (cancel_epi t.inv).mp
  rw [Iso.inv_hom_id_assoc]
  have td : H.map (D.map d.inv) = t.inv := diagonalLaw J data₀ T X y
  rw [← td,← H.map_comp,← H.map_comp,← H.map_comp]
  simp only [Category.assoc,k]

def forwardInterchanger :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)))
      (Pseudofunctor.StrongTrans.homCategory (F := (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))) (G := ((reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J))))
      (Pseudofunctor.StrongTrans.vcomp (unitD J data₀) (sf J data₀).triangle) (Pseudofunctor.StrongTrans.vcomp (unitD J data₀) (sr J data₀).triangle) :=
  Pseudofunctor.StrongTrans.isoMk (η := (Pseudofunctor.StrongTrans.vcomp (unitD J data₀) (sf J data₀).triangle)) (θ := (Pseudofunctor.StrongTrans.vcomp (unitD J data₀) (sr J data₀).triangle))
    (forwardCell J data₀) (by
      intro A B p
      have h := (forwardPaste J data₀).hom.as.naturality p
      rw [← forwardPoint J data₀ B, ← forwardPoint J data₀ A] at h
      exact h)

theorem forwardSwallowtail :
    forwardInterchanger J data₀ = forwardPaste J data₀ := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro A
  exact forwardPoint J data₀ A

def reverseInterchanger :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀)) (Pseudofunctor.id (StackObjects J)))
      (Pseudofunctor.StrongTrans.homCategory (F := ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀))) (G := (Pseudofunctor.id (StackObjects J))))
      (Pseudofunctor.StrongTrans.vcomp (tf J data₀).triangle (counitFor J data₀)) (Pseudofunctor.StrongTrans.vcomp (tr J data₀).triangle (counitFor J data₀)) :=
  Pseudofunctor.StrongTrans.isoMk (η := (Pseudofunctor.StrongTrans.vcomp (tf J data₀).triangle (counitFor J data₀))) (θ := (Pseudofunctor.StrongTrans.vcomp (tr J data₀).triangle (counitFor J data₀)))
    (reverseCell J data₀) (by
      intro A B p
      have h := (reversePaste J data₀).hom.as.naturality p
      rw [← reversePoint J data₀ B, ← reversePoint J data₀ A] at h
      exact h)

theorem reverseSwallowtail :
    reverseInterchanger J data₀ = reversePaste J data₀ := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro A
  exact reversePoint J data₀ A

def endo := (reflectD J data₀).comp (KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J)

def expansion : Pseudofunctor.StrongTrans (endo J data₀)
    ((endo J data₀).comp (endo J data₀)) where
  app A := (unitD J data₀).app ((endo J data₀).obj A)
  naturality p := (unitD J data₀).naturality ((endo J data₀).map p)
  naturality_naturality m := (unitD J data₀).naturality_naturality ((endo J data₀).map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id (endo J data₀) (unitD J data₀) A
    have t : ((Pseudofunctor.comp (endo J data₀) (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))).mapId A).hom =
        ((endo J data₀).mapId A).hom := by
      change ((endo J data₀).mapId A).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (endo J data₀) (unitD J data₀) p q
    have t : ((Pseudofunctor.comp (endo J data₀) (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}))).mapComp p q).hom =
        ((endo J data₀).mapComp p q).hom := by
      change ((endo J data₀).mapComp p q).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t] at h
    exact h

def iterateAt (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    Bicategory.Equivalence ((endo J data₀).obj A) ((endo J data₀).obj ((endo J data₀).obj A)) := by
  let X := (reflectD J data₀).obj A
  let e := KUOS.Architecture.DependentOriginationEtaV43.atObject (stackRound J data₀) X
  let Y := (reflectD J data₀).obj X.val
  let H := fun P Q => (forgetHom (fun B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => B.IsStack J) P Q).functor
  exact Bicategory.Equivalence.mkOfAdjointifyCounit (f := e.hom.hom) (g := e.inv.hom)
    ((H X X).mapIso e.unit) ((H Y Y).mapIso e.counit)

def flipIso (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (endo J data₀).map (data₀.edge A) ≅ data₀.edge ((endo J data₀).obj A) :=
  (forgetHom (fun B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => B.IsStack J)
    (data₀.out A) (data₀.out (data₀.out A).val)).functor.mapIso (swapAt J data₀ A).symm

def doubling : Bicategory.Equivalence (endo J data₀)
    ((endo J data₀).comp (endo J data₀)) := by
  let t := expansion J data₀
  let r : ∀ A, ((endo J data₀).comp (endo J data₀)).obj A ⟶ (endo J data₀).obj A :=
    fun A => (iterateAt J data₀ A).inv
  let D : ∀ A, Bicategory.Adjunction (t.app A) (r A) :=
    fun A => nativeAdjunctionOfEquivalence (iterateAt J data₀ A)
  letI : ∀ A, IsIso (D A).unit := fun A => by
    change IsIso (iterateAt J data₀ A).unit.hom
    infer_instance
  letI : ∀ A, IsIso (D A).counit := fun A => by
    change IsIso (iterateAt J data₀ A).counit.hom
    infer_instance
  exact mateEquivalence t r D

def multiply : Pseudofunctor.StrongTrans ((endo J data₀).comp (endo J data₀))
    (endo J data₀) := (doubling J data₀).inv

variable (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})

theorem multiplyApp :
    (multiply J data₀).app A =
      ((counitFor J data₀).app ((reflectD J data₀).obj A)).hom := rfl

theorem expansionApp :
    (doubling J data₀).hom.app A = (unitD J data₀).app ((endo J data₀).obj A) := rfl

def outerUnit :
    (unitD J data₀).app ((endo J data₀).obj A) ≫ (multiply J data₀).app A ≅
      𝟙 ((endo J data₀).obj A) :=
  (iterateAt J data₀ A).unit.symm

def innerUnit :
    (endo J data₀).map ((unitD J data₀).app A) ≫ (multiply J data₀).app A ≅
      𝟙 ((endo J data₀).obj A) :=
  whiskerRightIso (flipIso J data₀ A) ((multiply J data₀).app A) ≪≫ outerUnit J data₀ A

def inverseLaw :
    (multiply J data₀).app A ≫ (unitD J data₀).app ((endo J data₀).obj A) ≅
      𝟙 ((endo J data₀).obj ((endo J data₀).obj A)) :=
  (iterateAt J data₀ A).counit

def associativity :
    (endo J data₀).map ((multiply J data₀).app A) ≫ (multiply J data₀).app A ≅
      (multiply J data₀).app ((endo J data₀).obj A) ≫ (multiply J data₀).app A := by
  let e := counitFor J data₀
  let h := e.app ((reflectD J data₀).obj A)
  let c := e.naturality h
  have h₁ := congrArg InducedBicategory.Hom₂.hom c.hom_inv_id
  have h₂ := congrArg InducedBicategory.Hom₂.hom c.inv_hom_id
  exact {
    hom := c.hom.hom
    inv := c.inv.hom
    hom_inv_id := h₁
    inv_hom_id := h₂ }

theorem unitComponent :
    (doubling J data₀).unit.hom.as.app A = (outerUnit J data₀ A).inv := rfl

theorem counitComponent :
    (doubling J data₀).counit.hom.as.app A = (inverseLaw J data₀ A).hom := rfl

theorem compatibleTriangles :
    forwardInterchanger J data₀ = forwardPaste J data₀ ∧
    reverseInterchanger J data₀ = reversePaste J data₀ :=
  ⟨forwardSwallowtail J data₀, reverseSwallowtail J data₀⟩

def innerLeg : Pseudofunctor.StrongTrans (endo J data₀)
    ((endo J data₀).comp (endo J data₀)) where
  app A := (endo J data₀).map ((unitD J data₀).app A)
  naturality p := StrongTransPostcomposition.naturalityIso (endo J data₀) (unitD J data₀) p
  naturality_naturality m :=
    StrongTransPostcomposition.naturality_naturality (endo J data₀) (unitD J data₀) m
  naturality_id A := by
    have h := StrongTransPostcomposition.naturality_id (endo J data₀) (unitD J data₀) A
    have t : ((Pseudofunctor.comp (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (endo J data₀)).mapId A).hom =
        ((endo J data₀).mapId A).hom := by
      change (endo J data₀).map₂ (𝟙 (𝟙 A)) ≫ ((endo J data₀).mapId A).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPostcomposition.naturality_comp (endo J data₀) (unitD J data₀) p q
    have t : ((Pseudofunctor.comp (Pseudofunctor.id (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})) (endo J data₀)).mapComp p q).hom =
        ((endo J data₀).mapComp p q).hom := by
      change (endo J data₀).map₂ (𝟙 (p ≫ q)) ≫ ((endo J data₀).mapComp p q).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h

def exchangeGlobal :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (endo J data₀) ((endo J data₀).comp (endo J data₀)))
      (Pseudofunctor.StrongTrans.homCategory (F := (endo J data₀)) (G := ((endo J data₀).comp (endo J data₀))))
      (innerLeg J data₀) (expansion J data₀) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := innerLeg J data₀) (θ := expansion J data₀)
    (flipIso J data₀) ?_
  intro A B p
  have h := congrArg InducedBicategory.Hom₂.hom ((exchangeModification J data₀).hom.as.naturality p)
  let T := endo J data₀
  let d := data₀.edge A
  let e := data₀.edge B
  let q := T.map p
  change _ = (((T.mapComp p e).inv ≫ _ ≫ (T.mapComp d q).hom) ▷ _) ≫ _
  rw [(imagePair J data₀ p e).2,(imagePair J data₀ d q).1]
  exact h

def globalOuter :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (endo J data₀) (endo J data₀))
      (Pseudofunctor.StrongTrans.homCategory (F := (endo J data₀)) (G := (endo J data₀)))
      (Pseudofunctor.StrongTrans.vcomp (expansion J data₀) (multiply J data₀)) (Pseudofunctor.StrongTrans.id (endo J data₀)) :=
  (doubling J data₀).unit.symm

def globalInner :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (endo J data₀) (endo J data₀))
      (Pseudofunctor.StrongTrans.homCategory (F := (endo J data₀)) (G := (endo J data₀)))
      (Pseudofunctor.StrongTrans.vcomp (innerLeg J data₀) (multiply J data₀)) (Pseudofunctor.StrongTrans.id (endo J data₀)) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := (endo J data₀)) (G := (endo J data₀))
  exact (Bicategory.postcomp (endo J data₀) (multiply J data₀)).mapIso (exchangeGlobal J data₀) ≪≫ globalOuter J data₀

@[reducible]
def unitCategory : Category (Pseudofunctor.StrongTrans (endo J data₀) (endo J data₀)) :=
  Pseudofunctor.StrongTrans.homCategory (F := (endo J data₀)) (G := (endo J data₀))

@[reducible]
def productCategory : Category (Pseudofunctor.StrongTrans (((endo J data₀).comp (endo J data₀)).comp (endo J data₀)) (endo J data₀)) :=
  Pseudofunctor.StrongTrans.homCategory (F := (((endo J data₀).comp (endo J data₀)).comp (endo J data₀))) (G := (endo J data₀))

attribute [local instance] unitCategory productCategory

theorem innerComponent (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (globalInner J data₀).hom.as.app A = (innerUnit J data₀ A).hom := by
  have h : (doubling J data₀).unit.inv.as.app A = (outerUnit J data₀ A).hom := by
    apply (cancel_epi (outerUnit J data₀ A).inv).mp
    rw [Iso.inv_hom_id]
    exact congrArg (fun m => (Pseudofunctor.StrongTrans.Hom.as m).app A)
      (doubling J data₀).unit.hom_inv_id
  change (flipIso J data₀ A).hom ▷ (multiply J data₀).app A ≫
    (doubling J data₀).unit.inv.as.app A = _
  exact congrArg (fun t => (flipIso J data₀ A).hom ▷ (multiply J data₀).app A ≫ t) h

def firstLeg := StrongTransPostcomposition.strongTrans (endo J data₀) (multiply J data₀)

def secondLeg : Pseudofunctor.StrongTrans (((endo J data₀).comp (endo J data₀)).comp (endo J data₀)) ((endo J data₀).comp (endo J data₀)) where
  app A := (multiply J data₀).app ((endo J data₀).obj A)
  naturality p := (multiply J data₀).naturality ((endo J data₀).map p)
  naturality_naturality m := (multiply J data₀).naturality_naturality ((endo J data₀).map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id (endo J data₀) (multiply J data₀) A
    rw [← TripleComparison.mapId_hom (endo J data₀) (endo J data₀) (endo J data₀) A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (endo J data₀) (multiply J data₀) p q
    rw [← TripleComparison.mapComp_hom (endo J data₀) (endo J data₀) (endo J data₀) p q] at h
    exact h

theorem multiplySquare {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}} (p : A ⟶ B) :
    ((multiply J data₀).naturality p).hom =
      ((counitFor J data₀).naturality ((reflectD J data₀).map p)).hom.hom := by
  let L := (reflectD J data₀)
  let T := (endo J data₀)
  let d := expansion J data₀
  let r := multiply J data₀
  let g := T.map p
  let f := T.map g
  letI := data₀.test (T.obj A) (L.obj B)
  apply (Bicategory.precomp (T.obj B) (data₀.edge (T.obj A))).map_injective
  apply (cancel_mono (α_ (d.app A) (r.app A) g).inv).mp
  apply (cancel_epi (α_ (d.app A) f (r.app B)).hom).mp
  apply (cancel_epi (whiskerRightIso (d.naturality p) (r.app B)).hom).mp
  apply (cancel_epi (α_ g (d.app B) (r.app B)).inv).mp
  apply (cancel_epi (whiskerLeftIso g (outerUnit J data₀ B)).inv).mp
  have n := (doubling J data₀).unit.hom.as.naturality p
  have m := congrArg InducedBicategory.Hom₂.hom
    ((stackRound J data₀).unit.hom.as.naturality (L.map p))
  exact n.trans m.symm

theorem firstSquare {A B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}} (p : A ⟶ B) :
    ((firstLeg J data₀).naturality p).hom =
      (StrongTransPostcomposition.naturalityIso
        ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀))
        (counitFor J data₀) ((reflectD J data₀).map p)).hom.hom := by
  change ((endo J data₀).mapComp (((endo J data₀).comp (endo J data₀)).map p) ((multiply J data₀).app B)).inv ≫
    (endo J data₀).map₂ ((multiply J data₀).naturality p).hom ≫
    ((endo J data₀).mapComp ((multiply J data₀).app A) ((endo J data₀).map p)).hom = _
  rw [multiplySquare]
  let L := (reflectD J data₀)
  let g := (endo J data₀).map p
  let f := (endo J data₀).map g
  let h := (multiply J data₀).app A
  let k := (multiply J data₀).app B
  let m := ((counitFor J data₀).naturality (L.map p)).hom.hom
  change (𝟙 _ ≫ (L.mapComp f k).inv.hom) ≫ (L.map₂ m).hom ≫ ((L.mapComp h g).hom.hom ≫ 𝟙 _) =
    ((L.mapComp f k).inv ≫ L.map₂ (𝟙 (f ≫ k))).hom ≫ (L.map₂ m).hom ≫
      (L.map₂ (𝟙 (h ≫ g)) ≫ (L.mapComp h g).hom).hom
  rw [PrelaxFunctor.map₂_id, PrelaxFunctor.map₂_id, Category.comp_id, Category.id_comp]
  simp only [Category.id_comp, Category.comp_id]

def globalAssociativity :
    @CategoryTheory.Iso (Pseudofunctor.StrongTrans (((endo J data₀).comp (endo J data₀)).comp (endo J data₀)) (endo J data₀))
      (Pseudofunctor.StrongTrans.homCategory (F := (((endo J data₀).comp (endo J data₀)).comp (endo J data₀))) (G := (endo J data₀)))
      (Pseudofunctor.StrongTrans.vcomp (firstLeg J data₀) (multiply J data₀)) (Pseudofunctor.StrongTrans.vcomp (secondLeg J data₀) (multiply J data₀)) := by
  refine Pseudofunctor.StrongTrans.isoMk (η := Pseudofunctor.StrongTrans.vcomp (firstLeg J data₀) (multiply J data₀)) (θ := Pseudofunctor.StrongTrans.vcomp (secondLeg J data₀) (multiply J data₀))
    (associativity J data₀) ?_
  intro A B p
  let L := (reflectD J data₀)
  let R := KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J
  have h := congrArg InducedBicategory.Hom₂.hom
    (selfSquare (R.comp L) (counitFor J data₀) (L.map p))
  change _ ◁ _ ≫ ((α_ _ _ _).inv ≫ ((multiply J data₀).naturality ((endo J data₀).map p)).hom ▷ _ ≫
    (α_ _ _ _).hom ≫ _ ◁ ((multiply J data₀).naturality p).hom ≫ (α_ _ _ _).inv) =
    ((α_ _ _ _).inv ≫ ((firstLeg J data₀).naturality p).hom ▷ _ ≫
    (α_ _ _ _).hom ≫ _ ◁ ((multiply J data₀).naturality p).hom ≫ (α_ _ _ _).inv) ≫ _
  rw [firstSquare, multiplySquare, multiplySquare]
  simp only [Category.assoc]
  exact h

theorem associativityComponent (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) :
    (globalAssociativity J data₀).hom.as.app A = (associativity J data₀ A).hom := rfl

def mappedAssoc :
    (endo J data₀).map ((endo J data₀).map ((multiply J data₀).app A)) ≫
      (endo J data₀).map ((multiply J data₀).app A) ≅
    (endo J data₀).map ((multiply J data₀).app ((endo J data₀).obj A)) ≫
      (endo J data₀).map ((multiply J data₀).app A) := by
  let T := endo J data₀
  let m := (multiply J data₀).app A
  let n := (multiply J data₀).app (T.obj A)
  exact (T.mapComp (T.map m) m).symm ≪≫ T.map₂Iso (associativity J data₀ A) ≪≫
    T.mapComp n m

theorem mappedAssocSquare :
    (mappedAssoc J data₀ A).hom =
      (StrongTransPostcomposition.naturalityIso
        ((KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J).comp (reflectD J data₀))
        (counitFor J data₀) ((counitFor J data₀).app ((reflectD J data₀).obj A))).hom.hom := by
  let L := (reflectD J data₀)
  let T := endo J data₀
  let g := (multiply J data₀).app A
  let f := T.map g
  let h := (multiply J data₀).app (T.obj A)
  let m := (associativity J data₀ A).hom
  change (𝟙 _ ≫ (L.mapComp f g).inv.hom) ≫ (L.map₂ m).hom ≫ ((L.mapComp h g).hom.hom ≫ 𝟙 _) =
    ((L.mapComp f g).inv ≫ L.map₂ (𝟙 (f ≫ g))).hom ≫ (L.map₂ m).hom ≫
      (L.map₂ (𝟙 (h ≫ g)) ≫ (L.mapComp h g).hom).hom
  rw [PrelaxFunctor.map₂_id, PrelaxFunctor.map₂_id, Category.comp_id, Category.id_comp]
  simp only [Category.id_comp, Category.comp_id]

def fourSource :=
  (endo J data₀).map ((endo J data₀).map ((multiply J data₀).app A)) ≫
    (endo J data₀).map ((multiply J data₀).app A) ≫ (multiply J data₀).app A

def fourTarget :=
  ((multiply J data₀).app ((endo J data₀).obj ((endo J data₀).obj A)) ≫
    (multiply J data₀).app ((endo J data₀).obj A)) ≫ (multiply J data₀).app A

def shortPath : fourSource J data₀ A ≅ fourTarget J data₀ A := by
  let T := endo J data₀
  let μ := multiply J data₀
  let m := μ.app A
  let n := μ.app (T.obj A)
  let k := μ.app (T.obj (T.obj A))
  exact whiskerLeftIso (T.map (T.map m)) (associativity J data₀ A) ≪≫
    (α_ (T.map (T.map m)) n m).symm ≪≫
    whiskerRightIso (μ.naturality m) m ≪≫
    (α_ k (T.map m) m) ≪≫
    whiskerLeftIso k (associativity J data₀ A) ≪≫
    (α_ k n m).symm

def longPath : fourSource J data₀ A ≅ fourTarget J data₀ A := by
  let T := endo J data₀
  let μ := multiply J data₀
  let m := μ.app A
  let n := μ.app (T.obj A)
  exact (α_ (T.map (T.map m)) (T.map m) m).symm ≪≫
    whiskerRightIso (mappedAssoc J data₀ A) m ≪≫
    (α_ (T.map n) (T.map m) m) ≪≫
    whiskerLeftIso (T.map n) (associativity J data₀ A) ≪≫
    (α_ (T.map n) n m).symm ≪≫
    whiskerRightIso (associativity J data₀ (T.obj A)) m

theorem pentagonHom :
    (shortPath J data₀ A).hom = (longPath J data₀ A).hom := by
  let L := (reflectD J data₀)
  let R := KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J
  let e := counitFor J data₀
  have h := congrArg InducedBicategory.Hom₂.hom
    (selfSquare (R.comp L) e (e.app (L.obj A)))
  let m := (multiply J data₀).app A
  change _ ≫ _ ≫ ((multiply J data₀).naturality m).hom ▷ m ≫ _ ≫ _ ≫ _ =
    _ ≫ (mappedAssoc J data₀ A).hom ▷ m ≫ _ ≫ _ ≫ _ ≫ _
  rw [multiplySquare, mappedAssocSquare]
  exact h

theorem pentagon : shortPath J data₀ A = longPath J data₀ A := by
  apply Iso.ext
  exact pentagonHom J data₀ A

theorem outerComparison :
    ((contraction J data₀ ((reflectD J data₀).obj A)).hom).hom = (outerUnit J data₀ A).hom := by
  apply (cancel_epi (outerUnit J data₀ A).inv).mp
  rw [Iso.inv_hom_id]
  have h := congrArg InducedBicategory.Hom₂.hom
    (contraction J data₀ ((reflectD J data₀).obj A)).inv_hom_id
  exact h

@[reducible]
def reflectorCategory : Category (Pseudofunctor.StrongTrans
    (reflectD J data₀) (reflectD J data₀)) :=
  Pseudofunctor.StrongTrans.homCategory (F := (reflectD J data₀)) (G := (reflectD J data₀))

attribute [local instance] reflectorCategory

theorem innerComparison :
    ((leftModification J data₀).hom.as.app A).hom = (innerUnit J data₀ A).hom := by
  change (flipIso J data₀ A).hom ▷ (multiply J data₀).app A ≫
    (contraction J data₀ ((reflectD J data₀).obj A)).hom.hom = _
  exact congrArg (fun t => (flipIso J data₀ A).hom ▷ (multiply J data₀).app A ≫ t)
    (outerComparison J data₀ A)

theorem outerCoherence :
    let T := endo J data₀
    let m := (multiply J data₀).app A
    let n := (multiply J data₀).app (T.obj A)
    let u := (unitD J data₀).app (T.obj A)
    let v := (unitD J data₀).app (T.obj (T.obj A))
    m ◁ (outerUnit J data₀ A).hom ≫ (ρ_ m).hom ≫ (λ_ m).inv =
      ((α_ m u m).inv ≫ ((unitD J data₀).naturality m).hom ▷ m ≫
       (α_ v (T.map m) m).hom ≫ v ◁ (associativity J data₀ A).hom ≫
       (α_ v n m).inv) ≫ (outerUnit J data₀ (T.obj A)).hom ▷ m := by
  intro T m n u v
  let L := (reflectD J data₀)
  let e := counitFor J data₀
  have h := congrArg InducedBicategory.Hom₂.hom
    ((stackRound J data₀).unit.inv.as.naturality (e.app (L.obj A)))
  rw [← outerComparison J data₀ A, ← outerComparison J data₀ (T.obj A)]
  exact h

theorem middleCoherence :
    let T := endo J data₀
    let m := (multiply J data₀).app A
    let n := (multiply J data₀).app (T.obj A)
    let u := (unitD J data₀).app (T.obj A)
    (α_ (T.map u) n m).hom ≫ T.map u ◁ (associativity J data₀ A).inv ≫
      (α_ (T.map u) (T.map m) m).inv ≫ (T.mapComp u m).inv ▷ m =
    ((innerUnit J data₀ (T.obj A)).hom ≫ (T.mapId (T.obj A)).inv ≫
      T.map₂ (outerUnit J data₀ A).inv) ▷ m := by
  intro T m n u
  let L := (reflectD J data₀)
  have h := congrArg InducedBicategory.Hom₂.hom (reversePoint J data₀ (L.obj A))
  change _ ≫ _ ≫ _ ≫ (𝟙 _ ≫ (L.mapComp u m).inv.hom) ▷ m =
    (_ ≫ (𝟙 _ ≫ (L.mapId (T.obj A)).inv.hom) ≫ _) ▷ m
  rw [Category.id_comp, Category.id_comp]
  rw [← innerComparison J data₀ (T.obj A)]
  exact h



theorem innerCoherence :
    let T := endo J data₀
    let m := (multiply J data₀).app A
    let n := (multiply J data₀).app (T.obj A)
    let u := (unitD J data₀).app A
    let g := T.map u
    let d := (innerUnit J data₀ A).hom
    T.map₂ d ▷ m ≫ (T.mapId (T.obj A)).hom ▷ m ≫ (λ_ m).hom ≫ (ρ_ m).inv =
    ((T.mapComp g m).hom ▷ m ≫ (α_ (T.map g) (T.map m) m).hom ≫
      T.map g ◁ (associativity J data₀ A).hom ≫
      (α_ (T.map g) n m).inv ≫ ((multiply J data₀).naturality u).hom ▷ m ≫
      (α_ m g m).hom) ≫ m ◁ d := by
  intro T m n u g d
  let L := (reflectD J data₀)
  let R := KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,u,u,u} J
  let e := counitFor J data₀
  have h := congrArg InducedBicategory.Hom₂.hom
    (unitSquare (R.comp L) e (X := L.obj A) (L.map u) ((leftModification J data₀).hom.as.app A))
  dsimp only [d]
  rw [multiplySquare, ← innerComparison J data₀ A]
  have hc : ((R.comp L).mapComp (L.map u) (e.app (L.obj A))).hom =
      (L.mapComp g m).hom := by
    change L.map₂ (𝟙 (g ≫ m)) ≫ (L.mapComp g m).hom = _
    rw [PrelaxFunctor.map₂_id, Category.id_comp]
  have hi' : ((R.comp L).mapId (L.obj A)).hom = (L.mapId (T.obj A)).hom := by
    change L.map₂ (𝟙 (𝟙 (T.obj A))) ≫ (L.mapId (T.obj A)).hom = _
    rw [PrelaxFunctor.map₂_id, Category.id_comp]
  rw [hc, hi'] at h
  change _ ≫ ((L.mapId (T.obj A)).hom.hom ≫ 𝟙 _) ▷ m ≫ _ ≫ _ =
    (((L.mapComp g m).hom.hom ≫ 𝟙 _) ▷ m ≫ _ ≫ _ ≫ _ ≫ _ ≫ _) ≫ _
  rw [Category.comp_id, Category.comp_id]
  exact h

@[reducible]
def twice := (endo J data₀).comp (endo J data₀)
@[reducible]
def thrice := (twice J data₀).comp (endo J data₀)
@[reducible]
def four := (thrice J data₀).comp (endo J data₀)

def innermost : (four J data₀) ⟶ (thrice J data₀) :=
  StrongTransPostcomposition.strongTrans (endo J data₀) (firstLeg J data₀)

def central : (four J data₀) ⟶ (thrice J data₀) :=
  StrongTransPostcomposition.strongTrans (endo J data₀) (secondLeg J data₀)

def outermost : Pseudofunctor.StrongTrans (four J data₀) (thrice J data₀) where
  app X := (multiply J data₀).app ((twice J data₀).obj X)
  naturality p := (multiply J data₀).naturality ((twice J data₀).map p)
  naturality_naturality m := (multiply J data₀).naturality_naturality ((twice J data₀).map₂ m)
  naturality_id X := by
    have h := StrongTransPrecomposition.naturality_id (twice J data₀) (multiply J data₀) X
    rw [← TripleComparison.mapId_hom (twice J data₀) (endo J data₀) (endo J data₀) X] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (twice J data₀) (multiply J data₀) p q
    rw [← TripleComparison.mapComp_hom (twice J data₀) (endo J data₀) (endo J data₀) p q] at h
    exact h

def fourStart : (four J data₀) ⟶ (endo J data₀) :=
  (innermost J data₀) ≫ ((firstLeg J data₀) : (thrice J data₀) ⟶ (twice J data₀)) ≫ (multiply J data₀)

def fourEnd : (four J data₀) ⟶ (endo J data₀) :=
  (((outermost J data₀) : (four J data₀) ⟶ (thrice J data₀)) ≫ (secondLeg J data₀)) ≫ (multiply J data₀)

theorem startApp : (fourStart J data₀ : (four J data₀) ⟶ (endo J data₀)).app A = fourSource J data₀ A := rfl
theorem endApp : (fourEnd J data₀ : (four J data₀) ⟶ (endo J data₀)).app A = fourTarget J data₀ A := rfl

def mappedGlobal : ((innermost J data₀) ≫ ((firstLeg J data₀) : (thrice J data₀) ⟶ (twice J data₀))) ≅ ((central J data₀) ≫ ((firstLeg J data₀) : (thrice J data₀) ⟶ (twice J data₀))) := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := (four J data₀)) (G := (twice J data₀))
  exact (PostcompositionVcomp.comparisonIso (endo J data₀) (firstLeg J data₀) (multiply J data₀)).symm ≪≫
    StrongTransPostcomposition.iso (endo J data₀) (globalAssociativity J data₀) ≪≫
    PostcompositionVcomp.comparisonIso (endo J data₀) (secondLeg J data₀) (multiply J data₀)

def shiftedGlobal : ((central J data₀) ≫ ((secondLeg J data₀) : (thrice J data₀) ⟶ (twice J data₀))) ≅ (((outermost J data₀) : (four J data₀) ⟶ (thrice J data₀)) ≫ (secondLeg J data₀)) := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := Pseudofunctor.StrongTrans.vcomp (central J data₀) (secondLeg J data₀))
    (θ := Pseudofunctor.StrongTrans.vcomp (outermost J data₀) (secondLeg J data₀))
    (fun X => associativity J data₀ ((endo J data₀).obj X)) ?_
  intro X Y p
  exact (globalAssociativity J data₀).hom.as.naturality ((endo J data₀).map p)

def globalLong : (fourStart J data₀) ≅ (fourEnd J data₀) := by
  let f : (thrice J data₀) ⟶ (twice J data₀) := (firstLeg J data₀)
  let g : (thrice J data₀) ⟶ (twice J data₀) := (secondLeg J data₀)
  let m : (twice J data₀) ⟶ (endo J data₀) := (multiply J data₀)
  exact (α_ (innermost J data₀) f m).symm ≪≫
    whiskerRightIso (mappedGlobal J data₀) m ≪≫
    (α_ (central J data₀) f m) ≪≫
    whiskerLeftIso (central J data₀) (globalAssociativity J data₀) ≪≫
    (α_ (central J data₀) g m).symm ≪≫
    whiskerRightIso (shiftedGlobal J data₀) m

theorem longApp :
    (globalLong J data₀).hom.as.app A = (longPath J data₀ A).hom := rfl

def globalShort : (fourStart J data₀) ≅ (fourEnd J data₀) := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := fourStart J data₀) (θ := fourEnd J data₀)
    (shortPath J data₀) ?_
  intro X Y p
  have h := (globalLong J data₀).hom.as.naturality p
  rw [longApp J data₀ Y, longApp J data₀ X, ← pentagonHom J data₀ Y, ← pentagonHom J data₀ X] at h
  exact h

theorem shortApp :
    (globalShort J data₀).hom.as.app A = (shortPath J data₀ A).hom := rfl

theorem globalPentagon :
    globalShort J data₀ = globalLong J data₀ := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact pentagonHom J data₀ X

theorem outerApp :
    (globalOuter J data₀).hom.as.app A = (outerUnit J data₀ A).hom := by
  apply (cancel_epi (outerUnit J data₀ A).inv).mp
  rw [Iso.inv_hom_id]
  exact congrArg (fun m => (Pseudofunctor.StrongTrans.Hom.as m).app A)
    (doubling J data₀).unit.hom_inv_id

def outerStart : (twice J data₀) ⟶ (endo J data₀) := ((multiply J data₀) : (twice J data₀) ⟶ (endo J data₀)) ≫ ((expansion J data₀) : (endo J data₀) ⟶ (twice J data₀)) ≫ (multiply J data₀)
def outerEnd : (twice J data₀) ⟶ (endo J data₀) := 𝟙 (twice J data₀) ≫ (multiply J data₀)

def outerDirect : outerStart J data₀ ≅ outerEnd J data₀ := by
  let m : (twice J data₀) ⟶ (endo J data₀) := (multiply J data₀)
  exact whiskerLeftIso m (globalOuter J data₀) ≪≫ (ρ_ m) ≪≫ (λ_ m).symm

def outerCell : (outerStart J data₀).app A ≅ (outerEnd J data₀).app A := by
  let m := (multiply J data₀).app A
  let n := (multiply J data₀).app ((endo J data₀).obj A)
  let u := (expansion J data₀).app A
  let v := (expansion J data₀).app ((endo J data₀).obj A)
  exact ((α_ m u m).symm ≪≫ whiskerRightIso ((unitD J data₀).naturality m) m ≪≫
    (α_ v ((endo J data₀).map m) m) ≪≫ whiskerLeftIso v (associativity J data₀ A) ≪≫
    (α_ v n m).symm) ≪≫ whiskerRightIso (outerUnit J data₀ ((endo J data₀).obj A)) m

theorem outerCellEq :
    (outerDirect J data₀).hom.as.app A = (outerCell J data₀ A).hom := by
  let m := (multiply J data₀).app A
  change m ◁ (globalOuter J data₀).hom.as.app A ≫ (ρ_ m).hom ≫ (λ_ m).inv = _
  rw [outerApp]
  exact outerCoherence J data₀ A

def middleLeg : (twice J data₀) ⟶ (thrice J data₀) := StrongTransPostcomposition.strongTrans (endo J data₀) (expansion J data₀)

def shiftedInner : ((middleLeg J data₀) ≫ (secondLeg J data₀)) ≅ 𝟙 (twice J data₀) := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := Pseudofunctor.StrongTrans.vcomp (middleLeg J data₀) (secondLeg J data₀))
    (θ := Pseudofunctor.StrongTrans.id (twice J data₀))
    (fun X => innerUnit J data₀ ((endo J data₀).obj X)) ?_
  intro X Y p
  have h := (globalInner J data₀).hom.as.naturality ((endo J data₀).map p)
  rw [innerComponent J data₀ ((endo J data₀).obj Y), innerComponent J data₀ ((endo J data₀).obj X)] at h
  exact h

def middleStart : (twice J data₀) ⟶ (endo J data₀) := ((middleLeg J data₀) ≫ (secondLeg J data₀)) ≫ (multiply J data₀)
def middleEnd : (twice J data₀) ⟶ (endo J data₀) :=
  (StrongTransPostcomposition.strongTrans (endo J data₀) (Pseudofunctor.StrongTrans.vcomp (expansion J data₀) (multiply J data₀)) : (twice J data₀) ⟶ (twice J data₀)) ≫ (multiply J data₀)

def middleDirect : middleStart J data₀ ≅ middleEnd J data₀ := by
  letI := Pseudofunctor.StrongTrans.homCategory (F := (twice J data₀)) (G := (twice J data₀))
  exact whiskerRightIso (shiftedInner J data₀ ≪≫
    (StrongTransPostcomposition.identityIso (endo J data₀) (endo J data₀)).symm ≪≫
    (StrongTransPostcomposition.iso (endo J data₀) (globalOuter J data₀)).symm) ((multiply J data₀) : (twice J data₀) ⟶ (endo J data₀))

def middleCell : (middleStart J data₀).app A ≅ (middleEnd J data₀).app A := by
  let m := (multiply J data₀).app A
  let n := (multiply J data₀).app ((endo J data₀).obj A)
  let u := (expansion J data₀).app A
  exact (α_ ((endo J data₀).map u) n m) ≪≫ whiskerLeftIso ((endo J data₀).map u) (associativity J data₀ A).symm ≪≫
    (α_ ((endo J data₀).map u) ((endo J data₀).map m) m).symm ≪≫ whiskerRightIso ((endo J data₀).mapComp u m).symm m

theorem middleCellEq :
    (middleDirect J data₀).hom.as.app A = (middleCell J data₀ A).hom :=
  (middleCoherence J data₀ A).symm

def innerStart : (twice J data₀) ⟶ (endo J data₀) :=
  (StrongTransPostcomposition.strongTrans (endo J data₀) (Pseudofunctor.StrongTrans.vcomp (innerLeg J data₀) (multiply J data₀)) : (twice J data₀) ⟶ (twice J data₀)) ≫ (multiply J data₀)
def innerEnd : (twice J data₀) ⟶ (endo J data₀) := ((multiply J data₀) : (twice J data₀) ⟶ (endo J data₀)) ≫ 𝟙 (endo J data₀)

def innerDirect : innerStart J data₀ ≅ innerEnd J data₀ := by
  let m : (twice J data₀) ⟶ (endo J data₀) := (multiply J data₀)
  exact whiskerRightIso (StrongTransPostcomposition.iso (endo J data₀) (globalInner J data₀)) m ≪≫
    whiskerRightIso (StrongTransPostcomposition.identityIso (endo J data₀) (endo J data₀)) m ≪≫ (λ_ m) ≪≫ (ρ_ m).symm

def innerCell : (innerStart J data₀).app A ≅ (innerEnd J data₀).app A := by
  let m := (multiply J data₀).app A
  let n := (multiply J data₀).app ((endo J data₀).obj A)
  let u := (unitD J data₀).app A
  let g := (endo J data₀).map u
  exact (whiskerRightIso ((endo J data₀).mapComp g m) m ≪≫ (α_ ((endo J data₀).map g) ((endo J data₀).map m) m) ≪≫
    whiskerLeftIso ((endo J data₀).map g) (associativity J data₀ A) ≪≫ (α_ ((endo J data₀).map g) n m).symm ≪≫
    whiskerRightIso ((multiply J data₀).naturality u) m ≪≫ (α_ m g m)) ≪≫ whiskerLeftIso m (innerUnit J data₀ A)

theorem innerCellEq :
    (innerDirect J data₀).hom.as.app A = (innerCell J data₀ A).hom := by
  let m := (multiply J data₀).app A
  change (endo J data₀).map₂ ((globalInner J data₀).hom.as.app A) ▷ m ≫
    ((endo J data₀).mapId ((endo J data₀).obj A)).hom ▷ m ≫ (λ_ m).hom ≫ (ρ_ m).inv = _
  rw [innerComponent]
  exact innerCoherence J data₀ A

def outerPasted : outerStart J data₀ ≅ outerEnd J data₀ := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := outerStart J data₀) (θ := outerEnd J data₀)
    (outerCell J data₀) ?_
  intro X Y p
  have h := (outerDirect J data₀).hom.as.naturality p
  rw [outerCellEq J data₀ Y, outerCellEq J data₀ X] at h
  exact h

theorem outerEquation : outerDirect J data₀ = outerPasted J data₀ := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact outerCellEq J data₀ X

def middlePasted : middleStart J data₀ ≅ middleEnd J data₀ := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := middleStart J data₀) (θ := middleEnd J data₀)
    (middleCell J data₀) ?_
  intro X Y p
  have h := (middleDirect J data₀).hom.as.naturality p
  rw [middleCellEq J data₀ Y, middleCellEq J data₀ X] at h
  exact h

theorem middleEquation : middleDirect J data₀ = middlePasted J data₀ := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact middleCellEq J data₀ X

def innerPasted : innerStart J data₀ ≅ innerEnd J data₀ := by
  refine Pseudofunctor.StrongTrans.isoMk
    (η := innerStart J data₀) (θ := innerEnd J data₀)
    (innerCell J data₀) ?_
  intro X Y p
  have h := (innerDirect J data₀).hom.as.naturality p
  rw [innerCellEq J data₀ Y, innerCellEq J data₀ X] at h
  exact h

theorem innerEquation : innerDirect J data₀ = innerPasted J data₀ := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro X
  exact innerCellEq J data₀ X

theorem coherence :
    globalShort J data₀ = globalLong J data₀ ∧
    outerDirect J data₀ = outerPasted J data₀ ∧
    middleDirect J data₀ = middlePasted J data₀ ∧
    innerDirect J data₀ = innerPasted J data₀ :=
  ⟨globalPentagon J data₀, outerEquation J data₀, middleEquation J data₀, innerEquation J data₀⟩

def stackData : MonadData (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) where
  T := endo J data₀
  η := unitD J data₀
  μ := multiply J data₀
  outer := globalOuter J data₀
  inner := globalInner J data₀
  assoc := globalAssociativity J data₀
  l := outerUnit J data₀
  r := innerUnit J data₀
  a := associativity J data₀
  l_spec := outerApp J data₀
  r_spec := innerComponent J data₀
  a_spec := associativityComponent J data₀

def stackMonad : IdempotentPseudomonad (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}) where
  data := stackData J data₀
  double := doubling J data₀
  forward := rfl
  backward := rfl
  pentagon := ⟨globalShort J data₀, globalLong J data₀, shortApp J data₀, longApp J data₀,
    globalPentagon J data₀⟩
  outerLaw := ⟨outerDirect J data₀, outerPasted J data₀,
    fun X => (outerCellEq J data₀ X).trans (outerCoherence J data₀ X).symm,
    fun _ => rfl, outerEquation J data₀⟩
  middleLaw := ⟨middleDirect J data₀, middlePasted J data₀,
    fun X => (middleCellEq J data₀ X).trans (middleCoherence J data₀ X),
    fun _ => rfl, middleEquation J data₀⟩
  innerLaw := ⟨innerDirect J data₀, innerPasted J data₀,
    fun X => (innerCellEq J data₀ X).trans (innerCoherence J data₀ X).symm,
    fun _ => rfl, innerEquation J data₀⟩

theorem stackPaths :
    (stackMonad J data₀).pentagon.lhs = globalShort J data₀ ∧
    (stackMonad J data₀).pentagon.rhs = globalLong J data₀ ∧
    (stackMonad J data₀).outerLaw.lhs = outerDirect J data₀ ∧
    (stackMonad J data₀).outerLaw.rhs = outerPasted J data₀ ∧
    (stackMonad J data₀).middleLaw.lhs = middleDirect J data₀ ∧
    (stackMonad J data₀).middleLaw.rhs = middlePasted J data₀ ∧
    (stackMonad J data₀).innerLaw.lhs = innerDirect J data₀ ∧
    (stackMonad J data₀).innerLaw.rhs = innerPasted J data₀ :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

def arbitraryMonad := stackMonad J (constructed J)
theorem arbitrarySwallowtails :
    forwardInterchanger J (constructed J) = forwardPaste J (constructed J) ∧
    reverseInterchanger J (constructed J) = reversePaste J (constructed J) :=
  compatibleTriangles J (constructed J)
end Coherence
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
#print axioms swapInverse
#print axioms forwardPoint
#print axioms diagonalLaw
#print axioms reversePoint
#print axioms forwardInterchanger
#print axioms forwardSwallowtail
#print axioms reverseInterchanger
#print axioms reverseSwallowtail
#print axioms endo
#print axioms expansion
#print axioms iterateAt
#print axioms flipIso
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
#print axioms mappedAssoc
#print axioms mappedAssocSquare
#print axioms fourSource
#print axioms fourTarget
#print axioms shortPath
#print axioms longPath
#print axioms pentagonHom
#print axioms pentagon
#print axioms outerComparison
#print axioms reflectorCategory
#print axioms innerComparison
#print axioms outerCoherence
#print axioms middleCoherence
#print axioms innerCoherence
#print axioms twice
#print axioms thrice
#print axioms four
#print axioms innermost
#print axioms central
#print axioms outermost
#print axioms fourStart
#print axioms fourEnd
#print axioms startApp
#print axioms endApp
#print axioms mappedGlobal
#print axioms shiftedGlobal
#print axioms globalLong
#print axioms longApp
#print axioms globalShort
#print axioms shortApp
#print axioms globalPentagon
#print axioms outerApp
#print axioms outerStart
#print axioms outerEnd
#print axioms outerDirect
#print axioms outerCell
#print axioms outerCellEq
#print axioms middleLeg
#print axioms shiftedInner
#print axioms middleStart
#print axioms middleEnd
#print axioms middleDirect
#print axioms middleCell
#print axioms middleCellEq
#print axioms innerStart
#print axioms innerEnd
#print axioms innerDirect
#print axioms innerCell
#print axioms innerCellEq
#print axioms outerPasted
#print axioms outerEquation
#print axioms middlePasted
#print axioms middleEquation
#print axioms innerPasted
#print axioms innerEquation
#print axioms coherence
#print axioms stackData
#print axioms stackMonad
#print axioms stackPaths
#print axioms arbitraryMonad
#print axioms arbitrarySwallowtails
end KUOS.Architecture.DependentOriginationEtaV127
