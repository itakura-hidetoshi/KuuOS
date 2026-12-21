import KUOS.Architecture.DependentOriginationEtaV36

/-! Fourfold stack reflection and the multiplication pentagon.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV37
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
open KUOS.Architecture.DependentOriginationEtaV36
attribute [local instance] unitCategory productCategory
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u v a b
variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

variable (A : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b})

def mappedAssoc :
    (endo J hi).map ((endo J hi).map ((multiply J hi).app A)) ≫
      (endo J hi).map ((multiply J hi).app A) ≅
    (endo J hi).map ((multiply J hi).app ((endo J hi).obj A)) ≫
      (endo J hi).map ((multiply J hi).app A) := by
  let T := endo.{u,v,a,b} J hi
  let m := (multiply J hi).app A
  let n := (multiply J hi).app (T.obj A)
  exact (T.mapComp (T.map m) m).symm ≪≫ T.map₂Iso (associativity J hi A) ≪≫
    T.mapComp n m

theorem mappedAssocSquare :
    (mappedAssoc J hi A).hom =
      (StrongTransPostcomposition.naturalityIso
        ((KUOS.Architecture.DependentOriginationEtaV32.inclusion J).comp (reflector J hi))
        (stackCounit J hi) ((stackCounit J hi).app ((reflector J hi).obj A))).hom.hom := by
  let L := (reflector.{u,v,a,b} J hi)
  let T := endo.{u,v,a,b} J hi
  let g := (multiply J hi).app A
  let f := T.map g
  let h := (multiply J hi).app (T.obj A)
  let m := (associativity J hi A).hom
  change (𝟙 _ ≫ (L.mapComp f g).inv.hom) ≫ (L.map₂ m).hom ≫ ((L.mapComp h g).hom.hom ≫ 𝟙 _) =
    ((L.mapComp f g).inv ≫ L.map₂ (𝟙 (f ≫ g))).hom ≫ (L.map₂ m).hom ≫
      (L.map₂ (𝟙 (h ≫ g)) ≫ (L.mapComp h g).hom).hom
  rw [PrelaxFunctor.map₂_id, PrelaxFunctor.map₂_id, Category.comp_id, Category.id_comp]
  simp only [Category.id_comp, Category.comp_id]

def fourSource :=
  (endo J hi).map ((endo J hi).map ((multiply J hi).app A)) ≫
    (endo J hi).map ((multiply J hi).app A) ≫ (multiply J hi).app A

def fourTarget :=
  ((multiply J hi).app ((endo J hi).obj ((endo J hi).obj A)) ≫
    (multiply J hi).app ((endo J hi).obj A)) ≫ (multiply J hi).app A

def shortPath : fourSource J hi A ≅ fourTarget J hi A := by
  let T := endo.{u,v,a,b} J hi
  let μ := multiply.{u,v,a,b} J hi
  let m := μ.app A
  let n := μ.app (T.obj A)
  let k := μ.app (T.obj (T.obj A))
  exact whiskerLeftIso (T.map (T.map m)) (associativity J hi A) ≪≫
    (α_ (T.map (T.map m)) n m).symm ≪≫
    whiskerRightIso (μ.naturality m) m ≪≫
    (α_ k (T.map m) m) ≪≫
    whiskerLeftIso k (associativity J hi A) ≪≫
    (α_ k n m).symm

def longPath : fourSource J hi A ≅ fourTarget J hi A := by
  let T := endo.{u,v,a,b} J hi
  let μ := multiply.{u,v,a,b} J hi
  let m := μ.app A
  let n := μ.app (T.obj A)
  exact (α_ (T.map (T.map m)) (T.map m) m).symm ≪≫
    whiskerRightIso (mappedAssoc J hi A) m ≪≫
    (α_ (T.map n) (T.map m) m) ≪≫
    whiskerLeftIso (T.map n) (associativity J hi A) ≪≫
    (α_ (T.map n) n m).symm ≪≫
    whiskerRightIso (associativity J hi (T.obj A)) m

theorem pentagonHom :
    (shortPath J hi A).hom = (longPath J hi A).hom := by
  let L := (reflector.{u,v,a,b} J hi)
  let R := KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J
  let e := stackCounit.{u,v,a,b} J hi
  have h := congrArg InducedBicategory.Hom₂.hom
    (selfSquare (R.comp L) e (e.app (L.obj A)))
  let m := (multiply J hi).app A
  change _ ≫ _ ≫ ((multiply J hi).naturality m).hom ▷ m ≫ _ ≫ _ ≫ _ =
    _ ≫ (mappedAssoc J hi A).hom ▷ m ≫ _ ≫ _ ≫ _ ≫ _
  rw [multiplySquare, mappedAssocSquare]
  exact h

theorem pentagon : shortPath J hi A = longPath J hi A := by
  apply Iso.ext
  exact pentagonHom J hi A

theorem outerComparison :
    ((contraction J hi ((reflector J hi).obj A)).hom).hom = (outerUnit J hi A).hom := by
  apply (cancel_epi (outerUnit J hi A).inv).mp
  rw [Iso.inv_hom_id]
  have h := congrArg InducedBicategory.Hom₂.hom
    (contraction J hi ((reflector J hi).obj A)).inv_hom_id
  exact h

@[reducible]
def reflectorCategory : Category (Pseudofunctor.StrongTrans
    (reflector.{u,v,a,b} J hi) (reflector.{u,v,a,b} J hi)) :=
  Pseudofunctor.StrongTrans.homCategory (F := (reflector.{u,v,a,b} J hi)) (G := (reflector.{u,v,a,b} J hi))

attribute [local instance] reflectorCategory

theorem innerComparison :
    ((leftModification.{u,v,a,b} J hi).hom.as.app A).hom = (innerUnit J hi A).hom := by
  change (diagonalExchange J A).hom ▷ (multiply J hi).app A ≫
    (contraction J hi ((reflector J hi).obj A)).hom.hom = _
  exact congrArg (fun t => (diagonalExchange J A).hom ▷ (multiply J hi).app A ≫ t)
    (outerComparison J hi A)

theorem outerCoherence :
    let T := endo.{u,v,a,b} J hi
    let m := (multiply J hi).app A
    let n := (multiply J hi).app (T.obj A)
    let u := (unitInto J hi).app (T.obj A)
    let v := (unitInto J hi).app (T.obj (T.obj A))
    m ◁ (outerUnit J hi A).hom ≫ (ρ_ m).hom ≫ (λ_ m).inv =
      ((α_ m u m).inv ≫ ((unitInto J hi).naturality m).hom ▷ m ≫
       (α_ v (T.map m) m).hom ≫ v ◁ (associativity J hi A).hom ≫
       (α_ v n m).inv) ≫ (outerUnit J hi (T.obj A)).hom ▷ m := by
  intro T m n u v
  let L := (reflector.{u,v,a,b} J hi)
  let e := stackCounit.{u,v,a,b} J hi
  have h := congrArg InducedBicategory.Hom₂.hom
    ((stackEquivalence.{u,v,a,b} J hi).unit.inv.as.naturality (e.app (L.obj A)))
  rw [← outerComparison J hi A, ← outerComparison J hi (T.obj A)]
  exact h

theorem middleCoherence :
    let T := endo.{u,v,a,b} J hi
    let m := (multiply J hi).app A
    let n := (multiply J hi).app (T.obj A)
    let u := (unitInto J hi).app (T.obj A)
    (α_ (T.map u) n m).hom ≫ T.map u ◁ (associativity J hi A).inv ≫
      (α_ (T.map u) (T.map m) m).inv ≫ (T.mapComp u m).inv ▷ m =
    ((innerUnit J hi (T.obj A)).hom ≫ (T.mapId (T.obj A)).inv ≫
      T.map₂ (outerUnit J hi A).inv) ▷ m := by
  intro T m n u
  let L := (reflector.{u,v,a,b} J hi)
  have h := congrArg InducedBicategory.Hom₂.hom (reversePoint J hi (L.obj A))
  change _ ≫ _ ≫ _ ≫ (𝟙 _ ≫ (L.mapComp u m).inv.hom) ▷ m =
    (_ ≫ (𝟙 _ ≫ (L.mapId (T.obj A)).inv.hom) ≫ _) ▷ m
  rw [Category.id_comp, Category.id_comp]
  rw [← innerComparison J hi (T.obj A)]
  exact h

section General
universe w x y
variable {B : Type w} [Bicategory.{x,y} B] (F : Pseudofunctor B B)
variable (e : Pseudofunctor.StrongTrans F (Pseudofunctor.id B))

theorem unitSquare {X : B} (g : X ⟶ F.obj X) (d : g ≫ e.app X ⟶ 𝟙 X) :
    F.map₂ d ▷ e.app X ≫ (F.mapId X).hom ▷ e.app X ≫
      (λ_ (e.app X)).hom ≫ (ρ_ (e.app X)).inv =
    ((F.mapComp g (e.app X)).hom ▷ e.app X ≫
      (α_ (F.map g) (F.map (e.app X)) (e.app X)).hom ≫
      F.map g ◁ (e.naturality (e.app X)).hom ≫
      (α_ (F.map g) (e.app (F.obj X)) (e.app X)).inv ≫
      (e.naturality g).hom ▷ e.app X ≫ (α_ (e.app X) g (e.app X)).hom) ≫
      e.app X ◁ d := by
  have h : F.map₂ d ▷ e.app X ≫ (e.naturality (𝟙 X)).hom =
      (e.naturality (g ≫ e.app X)).hom ≫ e.app X ◁ d :=
    e.naturality_naturality d
  have q : (e.naturality (𝟙 X)).hom ≫ e.app X ◁ 𝟙 (𝟙 X) =
      (F.mapId X).hom ▷ e.app X ≫ (λ_ (e.app X)).hom ≫ (ρ_ (e.app X)).inv :=
    e.naturality_id X
  have t : e.app X ◁ 𝟙 (𝟙 X) = 𝟙 (e.app X ≫ 𝟙 X) :=
    Bicategory.whiskerLeft_id (e.app X) (𝟙 X)
  rw [t] at q
  have q' := (Category.comp_id (e.naturality (𝟙 X)).hom).symm.trans q
  rw [q', expandSquare F e g (e.app X)] at h
  exact h

end General

theorem innerCoherence :
    let T := endo.{u,v,a,b} J hi
    let m := (multiply J hi).app A
    let n := (multiply J hi).app (T.obj A)
    let u := (unitInto J hi).app A
    let g := T.map u
    let d := (innerUnit J hi A).hom
    T.map₂ d ▷ m ≫ (T.mapId (T.obj A)).hom ▷ m ≫ (λ_ m).hom ≫ (ρ_ m).inv =
    ((T.mapComp g m).hom ▷ m ≫ (α_ (T.map g) (T.map m) m).hom ≫
      T.map g ◁ (associativity J hi A).hom ≫
      (α_ (T.map g) n m).inv ≫ ((multiply J hi).naturality u).hom ▷ m ≫
      (α_ m g m).hom) ≫ m ◁ d := by
  intro T m n u g d
  let L := (reflector.{u,v,a,b} J hi)
  let R := KUOS.Architecture.DependentOriginationEtaV32.inclusion.{u,v,a,b} J
  let e := stackCounit.{u,v,a,b} J hi
  have h := congrArg InducedBicategory.Hom₂.hom
    (unitSquare (R.comp L) e (X := L.obj A) (L.map u) ((leftModification.{u,v,a,b} J hi).hom.as.app A))
  dsimp only [d]
  rw [multiplySquare, ← innerComparison J hi A]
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

end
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
#print axioms unitSquare
#print axioms innerCoherence
end KUOS.Architecture.DependentOriginationEtaV37
