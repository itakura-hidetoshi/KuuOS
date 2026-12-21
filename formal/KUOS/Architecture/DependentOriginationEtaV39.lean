import KUOS.Architecture.DependentOriginationEtaV38
import KUOS.DependentOriginationStrongTransPostcompositionVcompComparisonV5_71

/-! Coherent idempotent pseudomonads and stackification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV39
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
open KUOS.Architecture.DependentOriginationEtaV37
open KUOS.DependentOriginationStrongTransPostcompositionVcompComparisonV5_71.Generic
attribute [local instance] unitCategory productCategory
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe w x y u v a b
section General
variable {B : Type w} [Bicategory.{x,y} B] (T : Pseudofunctor B B)
variable (η : Pseudofunctor.StrongTrans (Pseudofunctor.id B) T)
variable (μ : Pseudofunctor.StrongTrans (T.comp T) T)

def insertOuter : Pseudofunctor.StrongTrans T
    (T.comp T) where
  app A := η.app (T.obj A)
  naturality p := η.naturality (T.map p)
  naturality_naturality m := η.naturality_naturality (T.map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id T η A
    have t : ((Pseudofunctor.comp T (Pseudofunctor.id B)).mapId A).hom =
        (T.mapId A).hom := by
      change (T.mapId A).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp T η p q
    have t : ((Pseudofunctor.comp T (Pseudofunctor.id B)).mapComp p q).hom =
        (T.mapComp p q).hom := by
      change (T.mapComp p q).hom ≫ 𝟙 _ = _
      rw [Category.comp_id]
    rw [t] at h
    exact h

def insertInner : Pseudofunctor.StrongTrans T
    (T.comp T) where
  app A := T.map (η.app A)
  naturality p := StrongTransPostcomposition.naturalityIso T η p
  naturality_naturality m :=
    StrongTransPostcomposition.naturality_naturality T η m
  naturality_id A := by
    have h := StrongTransPostcomposition.naturality_id T η A
    have t : ((Pseudofunctor.comp (Pseudofunctor.id B) T).mapId A).hom =
        (T.mapId A).hom := by
      change T.map₂ (𝟙 (𝟙 A)) ≫ (T.mapId A).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPostcomposition.naturality_comp T η p q
    have t : ((Pseudofunctor.comp (Pseudofunctor.id B) T).mapComp p q).hom =
        (T.mapComp p q).hom := by
      change T.map₂ (𝟙 (p ≫ q)) ≫ (T.mapComp p q).hom = _
      rw [PrelaxFunctor.map₂_id, Category.id_comp]
    rw [t] at h
    exact h

def shiftProduct : Pseudofunctor.StrongTrans ((T.comp T).comp T) (T.comp T) where
  app A := μ.app (T.obj A)
  naturality p := μ.naturality (T.map p)
  naturality_naturality m := μ.naturality_naturality (T.map₂ m)
  naturality_id A := by
    have h := StrongTransPrecomposition.naturality_id T μ A
    rw [← TripleComparison.mapId_hom T T T A] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp T μ p q
    rw [← TripleComparison.mapComp_hom T T T p q] at h
    exact h

structure MonadData (C : Type w) [Bicategory.{x,y} C] where
  T : Pseudofunctor C C
  η : Pseudofunctor.StrongTrans (Pseudofunctor.id C) T
  μ : Pseudofunctor.StrongTrans (T.comp T) T
  outer : @CategoryTheory.Iso (Pseudofunctor.StrongTrans T T)
    (Pseudofunctor.StrongTrans.homCategory (F := T) (G := T))
    (Pseudofunctor.StrongTrans.vcomp (insertOuter T η) μ) (Pseudofunctor.StrongTrans.id T)
  inner : @CategoryTheory.Iso (Pseudofunctor.StrongTrans T T)
    (Pseudofunctor.StrongTrans.homCategory (F := T) (G := T))
    (Pseudofunctor.StrongTrans.vcomp (insertInner T η) μ) (Pseudofunctor.StrongTrans.id T)
  assoc : @CategoryTheory.Iso (Pseudofunctor.StrongTrans ((T.comp T).comp T) T)
    (Pseudofunctor.StrongTrans.homCategory (F := (T.comp T).comp T) (G := T))
    (Pseudofunctor.StrongTrans.vcomp (StrongTransPostcomposition.strongTrans T μ) μ)
    (Pseudofunctor.StrongTrans.vcomp (shiftProduct T μ) μ)
  l : ∀ A, η.app (T.obj A) ≫ μ.app A ≅ 𝟙 (T.obj A)
  r : ∀ A, T.map (η.app A) ≫ μ.app A ≅ 𝟙 (T.obj A)
  a : ∀ A, T.map (μ.app A) ≫ μ.app A ≅ μ.app (T.obj A) ≫ μ.app A
  l_spec : ∀ A,
    (Pseudofunctor.StrongTrans.Hom.as
      (@CategoryTheory.Iso.hom _ (Pseudofunctor.StrongTrans.homCategory
        (F := T) (G := T)) _ _ outer)).app A = (l A).hom
  r_spec : ∀ A,
    (Pseudofunctor.StrongTrans.Hom.as
      (@CategoryTheory.Iso.hom _ (Pseudofunctor.StrongTrans.homCategory
        (F := T) (G := T)) _ _ inner)).app A = (r A).hom
  a_spec : ∀ A,
    (Pseudofunctor.StrongTrans.Hom.as
      (@CategoryTheory.Iso.hom _ (Pseudofunctor.StrongTrans.homCategory
        (F := (T.comp T).comp T) (G := T)) _ _ assoc)).app A = (a A).hom

structure GlobalLaw {P Q : Pseudofunctor B B} (s t : P ⟶ Q)
    (p q : ∀ X, s.app X ⟶ t.app X) where
  lhs : s ≅ t
  rhs : s ≅ t
  left_spec : ∀ X, lhs.hom.as.app X = p X
  right_spec : ∀ X, rhs.hom.as.app X = q X
  law : lhs = rhs

theorem componentLaw {P Q : Pseudofunctor B B} {s t : P ⟶ Q}
    {p q : ∀ X, s.app X ⟶ t.app X} (e : GlobalLaw s t p q) (X : B) : p X = q X := by
  rw [← e.left_spec, ← e.right_spec, e.law]

variable (D : MonadData B) (A : B)

@[reducible]
def twice := (D.T).comp (D.T)
@[reducible]
def thrice := (twice D).comp D.T
@[reducible]
def four := (thrice D).comp D.T

def innermost : (four D) ⟶ (thrice D) :=
  StrongTransPostcomposition.strongTrans (D.T) (StrongTransPostcomposition.strongTrans D.T D.μ)

def central : (four D) ⟶ (thrice D) :=
  StrongTransPostcomposition.strongTrans (D.T) (shiftProduct D.T D.μ)

def outermost : Pseudofunctor.StrongTrans (four D) (thrice D) where
  app X := (D.μ).app ((twice D).obj X)
  naturality p := (D.μ).naturality ((twice D).map p)
  naturality_naturality m := (D.μ).naturality_naturality ((twice D).map₂ m)
  naturality_id X := by
    have h := StrongTransPrecomposition.naturality_id (twice D) (D.μ) X
    rw [← TripleComparison.mapId_hom (twice D) (D.T) (D.T) X] at h
    exact h
  naturality_comp p q := by
    have h := StrongTransPrecomposition.naturality_comp (twice D) (D.μ) p q
    rw [← TripleComparison.mapComp_hom (twice D) (D.T) (D.T) p q] at h
    exact h

def fourStart : four D ⟶ D.T :=
  Pseudofunctor.StrongTrans.vcomp (innermost D)
    (Pseudofunctor.StrongTrans.vcomp (StrongTransPostcomposition.strongTrans D.T D.μ) D.μ)

def fourEnd : four D ⟶ D.T :=
  Pseudofunctor.StrongTrans.vcomp
    (Pseudofunctor.StrongTrans.vcomp (outermost D) (shiftProduct D.T D.μ)) D.μ

def outerStart : twice D ⟶ D.T :=
  Pseudofunctor.StrongTrans.vcomp D.μ
    (Pseudofunctor.StrongTrans.vcomp (insertOuter D.T D.η) D.μ)

def outerEnd : twice D ⟶ D.T :=
  Pseudofunctor.StrongTrans.vcomp (Pseudofunctor.StrongTrans.id (twice D)) D.μ

def outerCell : (outerStart D).app A ≅ (outerEnd D).app A := by
  let m := (D.μ).app A
  let n := (D.μ).app ((D.T).obj A)
  let u := (insertOuter D.T D.η).app A
  let v := (insertOuter D.T D.η).app ((D.T).obj A)
  exact ((α_ m u m).symm ≪≫ whiskerRightIso ((D.η).naturality m) m ≪≫
    (α_ v ((D.T).map m) m) ≪≫ whiskerLeftIso v (D.a A) ≪≫
    (α_ v n m).symm) ≪≫ whiskerRightIso (D.l ((D.T).obj A)) m

def middleLeg : (twice D) ⟶ (thrice D) := StrongTransPostcomposition.strongTrans (D.T) (insertOuter D.T D.η)

def middleStart : twice D ⟶ D.T :=
  Pseudofunctor.StrongTrans.vcomp
    (Pseudofunctor.StrongTrans.vcomp (middleLeg D) (shiftProduct D.T D.μ)) D.μ

def middleEnd : twice D ⟶ D.T :=
  Pseudofunctor.StrongTrans.vcomp (StrongTransPostcomposition.strongTrans D.T
    (Pseudofunctor.StrongTrans.vcomp (insertOuter D.T D.η) D.μ)) D.μ

def middleCell : (middleStart D).app A ≅ (middleEnd D).app A := by
  let m := (D.μ).app A
  let n := (D.μ).app ((D.T).obj A)
  let u := (insertOuter D.T D.η).app A
  exact (α_ ((D.T).map u) n m) ≪≫ whiskerLeftIso ((D.T).map u) (D.a A).symm ≪≫
    (α_ ((D.T).map u) ((D.T).map m) m).symm ≪≫ whiskerRightIso ((D.T).mapComp u m).symm m

def innerStart : twice D ⟶ D.T :=
  Pseudofunctor.StrongTrans.vcomp (StrongTransPostcomposition.strongTrans D.T
    (Pseudofunctor.StrongTrans.vcomp (insertInner D.T D.η) D.μ)) D.μ

def innerEnd : twice D ⟶ D.T :=
  Pseudofunctor.StrongTrans.vcomp D.μ (Pseudofunctor.StrongTrans.id D.T)

def innerCell : (innerStart D).app A ≅ (innerEnd D).app A := by
  let m := (D.μ).app A
  let n := (D.μ).app ((D.T).obj A)
  let u := (D.η).app A
  let g := (D.T).map u
  exact (whiskerRightIso ((D.T).mapComp g m) m ≪≫ (α_ ((D.T).map g) ((D.T).map m) m) ≪≫
    whiskerLeftIso ((D.T).map g) (D.a A) ≪≫ (α_ ((D.T).map g) n m).symm ≪≫
    whiskerRightIso ((D.μ).naturality u) m ≪≫ (α_ m g m)) ≪≫ whiskerLeftIso m (D.r A)

def mappedAssoc :
    D.T.map (D.T.map (D.μ.app A)) ≫
      D.T.map (D.μ.app A) ≅
    D.T.map (D.μ.app (D.T.obj A)) ≫
      D.T.map (D.μ.app A) := by
  let T := D.T
  let m := D.μ.app A
  let n := D.μ.app (T.obj A)
  exact (T.mapComp (T.map m) m).symm ≪≫ T.map₂Iso (D.a A) ≪≫
    T.mapComp n m

def shortPath : (fourStart D).app A ≅ (fourEnd D).app A := by
  let T := D.T
  let μ := D.μ
  let m := μ.app A
  let n := μ.app (T.obj A)
  let k := μ.app (T.obj (T.obj A))
  exact whiskerLeftIso (T.map (T.map m)) (D.a A) ≪≫
    (α_ (T.map (T.map m)) n m).symm ≪≫
    whiskerRightIso (μ.naturality m) m ≪≫
    (α_ k (T.map m) m) ≪≫
    whiskerLeftIso k (D.a A) ≪≫
    (α_ k n m).symm

def longPath : (fourStart D).app A ≅ (fourEnd D).app A := by
  let T := D.T
  let μ := D.μ
  let m := μ.app A
  let n := μ.app (T.obj A)
  exact (α_ (T.map (T.map m)) (T.map m) m).symm ≪≫
    whiskerRightIso (mappedAssoc D A) m ≪≫
    (α_ (T.map n) (T.map m) m) ≪≫
    whiskerLeftIso (T.map n) (D.a A) ≪≫
    (α_ (T.map n) n m).symm ≪≫
    whiskerRightIso (D.a (T.obj A)) m

def outerRoute : (outerStart D).app A ⟶ (outerEnd D).app A :=
  let m := D.μ.app A
  m ◁ (D.l A).hom ≫ (ρ_ m).hom ≫ (λ_ m).inv

def middleRoute : (middleStart D).app A ⟶ (middleEnd D).app A :=
  ((D.r (D.T.obj A)).hom ≫ (D.T.mapId (D.T.obj A)).inv ≫
    D.T.map₂ (D.l A).inv) ▷ D.μ.app A

def innerRoute : (innerStart D).app A ⟶ (innerEnd D).app A :=
  let m := D.μ.app A
  D.T.map₂ (D.r A).hom ▷ m ≫ (D.T.mapId (D.T.obj A)).hom ▷ m ≫
    (λ_ m).hom ≫ (ρ_ m).inv

structure IdempotentPseudomonad (C : Type w) [Bicategory.{x,y} C] where
  data : MonadData C
  double : Bicategory.Equivalence data.T (twice data)
  forward : double.hom = insertOuter data.T data.η
  backward : double.inv = data.μ
  pentagon : GlobalLaw (fourStart data) (fourEnd data)
    (fun X => (shortPath data X).hom) (fun X => (longPath data X).hom)
  outerLaw : GlobalLaw (outerStart data) (outerEnd data)
    (outerRoute data) (fun X => (outerCell data X).hom)
  middleLaw : GlobalLaw (middleStart data) (middleEnd data)
    (middleRoute data) (fun X => (middleCell data X).hom)
  innerLaw : GlobalLaw (innerStart data) (innerEnd data)
    (innerRoute data) (fun X => (innerCell data X).hom)

theorem pentagonAt (P : IdempotentPseudomonad B) (X : B) :
    shortPath P.data X = longPath P.data X :=
  Iso.ext (componentLaw P.pentagon X)

theorem unitsAt (P : IdempotentPseudomonad B) (X : B) :
    outerRoute P.data X = (outerCell P.data X).hom ∧
    middleRoute P.data X = (middleCell P.data X).hom ∧
    innerRoute P.data X = (innerCell P.data X).hom :=
  ⟨componentLaw P.outerLaw X, componentLaw P.middleLaw X, componentLaw P.innerLaw X⟩

end General

open KUOS.Architecture.DependentOriginationEtaV38
variable {K : Type u} [Category.{v} K] (J : GrothendieckTopology K)
variable (hi : ∀ {X Y : K} (g : X ⟶ Y), IsIso g)

def stackData : MonadData (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) where
  T := endo J hi
  η := unitInto J hi
  μ := multiply J hi
  outer := globalOuter J hi
  inner := globalInner J hi
  assoc := globalAssociativity J hi
  l := outerUnit J hi
  r := innerUnit J hi
  a := associativity J hi
  l_spec := outerApp J hi
  r_spec := innerComponent J hi
  a_spec := associativityComponent J hi

def stackMonad : IdempotentPseudomonad (Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{a,b}) where
  data := stackData J hi
  double := doubling J hi
  forward := rfl
  backward := rfl
  pentagon := ⟨globalShort J hi, globalLong J hi, shortApp J hi, longApp J hi,
    globalPentagon J hi⟩
  outerLaw := ⟨outerDirect J hi, outerPasted J hi,
    fun X => (outerCellEq J hi X).trans (outerCoherence J hi X).symm,
    fun _ => rfl, outerEquation J hi⟩
  middleLaw := ⟨middleDirect J hi, middlePasted J hi,
    fun X => (middleCellEq J hi X).trans (middleCoherence J hi X),
    fun _ => rfl, middleEquation J hi⟩
  innerLaw := ⟨innerDirect J hi, innerPasted J hi,
    fun X => (innerCellEq J hi X).trans (innerCoherence J hi X).symm,
    fun _ => rfl, innerEquation J hi⟩

theorem stackPaths :
    (stackMonad.{u,v,a,b} J hi).pentagon.lhs = globalShort J hi ∧
    (stackMonad.{u,v,a,b} J hi).pentagon.rhs = globalLong J hi ∧
    (stackMonad.{u,v,a,b} J hi).outerLaw.lhs = outerDirect J hi ∧
    (stackMonad.{u,v,a,b} J hi).outerLaw.rhs = outerPasted J hi ∧
    (stackMonad.{u,v,a,b} J hi).middleLaw.lhs = middleDirect J hi ∧
    (stackMonad.{u,v,a,b} J hi).middleLaw.rhs = middlePasted J hi ∧
    (stackMonad.{u,v,a,b} J hi).innerLaw.lhs = innerDirect J hi ∧
    (stackMonad.{u,v,a,b} J hi).innerLaw.rhs = innerPasted J hi :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

end
#print axioms insertOuter
#print axioms insertInner
#print axioms shiftProduct
#print axioms MonadData
#print axioms GlobalLaw
#print axioms componentLaw
#print axioms twice
#print axioms thrice
#print axioms four
#print axioms innermost
#print axioms central
#print axioms outermost
#print axioms fourStart
#print axioms fourEnd
#print axioms outerStart
#print axioms outerEnd
#print axioms outerCell
#print axioms middleLeg
#print axioms middleStart
#print axioms middleEnd
#print axioms middleCell
#print axioms innerStart
#print axioms innerEnd
#print axioms innerCell
#print axioms mappedAssoc
#print axioms shortPath
#print axioms longPath
#print axioms outerRoute
#print axioms middleRoute
#print axioms innerRoute
#print axioms IdempotentPseudomonad
#print axioms pentagonAt
#print axioms unitsAt
#print axioms stackData
#print axioms stackMonad
#print axioms stackPaths
end KUOS.Architecture.DependentOriginationEtaV39
