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
#print axioms outerCoherence
#print axioms middleCoherence
end KUOS.Architecture.DependentOriginationEtaV37
