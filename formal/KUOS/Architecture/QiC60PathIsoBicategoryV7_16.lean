import KUOS.Architecture.QiC60PathIsoCoherenceV7_15
import Mathlib.CategoryTheory.Bicategory.Basic

/-! Bicategory of face-supported path isomorphism descent data.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV716
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV714
open KUOS.Architecture.QiC60SharedEdgeV715
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}

variable (A B C D E : SelectedV688Vertex a b)


structure SelectedV716Vertex (a b : Fin 9) where
  val : SelectedV688Vertex a b

def selectedV716VertexEquiv : SelectedV716Vertex a b ≃ SelectedV688Vertex a b where
  toFun := SelectedV716Vertex.val
  invFun x := ⟨x⟩
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV716Natural {S T : Type} [Category.{0} S] [Category.{0} T]
    {F G : S ⥤ T} (e : F ≅ G) {X Y : S} (f : X ⟶ Y) :
    F.map f = (e.app X).hom ≫ G.map f ≫ (e.app Y).inv := by
  have h := e.hom.naturality f
  change F.map f ≫ (e.app Y).hom = (e.app X).hom ≫ G.map f at h
  rw [← Category.assoc, ← h, Category.assoc, Iso.hom_inv_id, Category.comp_id]

theorem selectedV716Exchange {X X' : SelectedV712Object A B}
    {Y Y' : SelectedV712Object B C} (f : X ⟶ X') (g : Y ⟶ Y') :
    (selectedV715Pre A B C X).map g ≫ (selectedV715Post A B C Y').map f =
    (selectedV715Post A B C Y).map f ≫ (selectedV715Pre A B C X').map g := by
  have l := selectedV715Interchange A B C (𝟙 X) g f (𝟙 Y')
  have r := selectedV715Interchange A B C f (𝟙 Y) (𝟙 X') g
  simp only [Category.id_comp, Category.comp_id] at l r
  exact l.symm.trans r

theorem selectedV716LeftComp (X : SelectedV712Object A B) (Y : SelectedV712Object B C)
    {Z Z' : SelectedV712Object C D} (f : Z ⟶ Z') :
    (selectedV715Pre A C D ((selectedV714Compose A B C).obj (X,Y))).map f =
      ((selectedV715Assoc A B C D).app ((X,Y),Z)).hom ≫
      (selectedV715Pre A B D X).map ((selectedV715Pre B C D Y).map f) ≫
      ((selectedV715Assoc A B C D).app ((X,Y),Z')).inv := by
  refine Eq.trans ?_ (selectedV716Natural (selectedV715Assoc A B C D)
    (((𝟙 X, 𝟙 Y), f) : ((X,Y),Z) ⟶ ((X,Y),Z')))
  exact congrArg (fun i => (selectedV714Compose A C D).map
    ((i,f) : ((selectedV714Compose A B C).obj (X,Y),Z) ⟶
      ((selectedV714Compose A B C).obj (X,Y),Z'))) ((selectedV714Compose A B C).map_id (X,Y)).symm

theorem selectedV716RightComp {X X' : SelectedV712Object A B} (f : X ⟶ X')
    (Y : SelectedV712Object B C) (Z : SelectedV712Object C D) :
    (selectedV715Post A B D ((selectedV714Compose B C D).obj (Y,Z))).map f =
      ((selectedV715Assoc A B C D).app ((X,Y),Z)).inv ≫
      (selectedV715Post A C D Z).map ((selectedV715Post A B C Y).map f) ≫
      ((selectedV715Assoc A B C D).app ((X',Y),Z)).hom := by
  refine Eq.trans ?_ (selectedV716Natural (selectedV715Assoc A B C D).symm
    (((f, 𝟙 Y), 𝟙 Z) : ((X,Y),Z) ⟶ ((X',Y),Z)))
  exact congrArg (fun i => (selectedV714Compose A B D).map
    ((f,i) : (X,(selectedV714Compose B C D).obj (Y,Z)) ⟶
      (X',(selectedV714Compose B C D).obj (Y,Z)))) ((selectedV714Compose B C D).map_id (Y,Z)).symm

instance selectedV716Bicategory : Bicategory.{0,0} (SelectedV716Vertex a b) where
  Hom P Q := SelectedV712Object P.val Q.val
  id P := selectedV715Unit P.val
  comp := fun {P Q R} X Y => (selectedV714Compose P.val Q.val R.val).obj (X,Y)
  homCategory P Q := selectedV712Category P.val Q.val
  whiskerLeft := fun {P Q R} X {_ _} f => (selectedV715Pre P.val Q.val R.val X).map f
  whiskerRight := fun {P Q R} {_ _} f Y => (selectedV715Post P.val Q.val R.val Y).map f
  associator := fun {P Q R S} X Y Z => (selectedV715Assoc P.val Q.val R.val S.val).app ((X,Y),Z)
  leftUnitor := fun {P Q} X => (selectedV715Left P.val Q.val).app X
  rightUnitor := fun {P Q} X => (selectedV715Right P.val Q.val).app X
  whiskerLeft_id := fun {P Q R} X Y => (selectedV715Pre P.val Q.val R.val X).map_id Y
  whiskerLeft_comp := fun {P Q R} X {_ _ _} f g => (selectedV715Pre P.val Q.val R.val X).map_comp f g
  id_whiskerLeft := fun {P Q} {_ _} f => selectedV716Natural (selectedV715Left P.val Q.val) f
  comp_whiskerLeft := fun {P Q R S} X Y {_ _} f => selectedV716LeftComp P.val Q.val R.val S.val X Y f
  id_whiskerRight := fun {P Q R} X Y => (selectedV715Post P.val Q.val R.val Y).map_id X
  comp_whiskerRight := fun {P Q R} {_ _ _} f g Y => (selectedV715Post P.val Q.val R.val Y).map_comp f g
  whiskerRight_id := fun {P Q} {_ _} f => selectedV716Natural (selectedV715Right P.val Q.val) f
  whiskerRight_comp := fun {P Q R S} {_ _} f Y Z => selectedV716RightComp P.val Q.val R.val S.val f Y Z
  whisker_assoc := fun {P Q R S} X {Y Y'} f Z =>
    selectedV716Natural (selectedV715Assoc P.val Q.val R.val S.val)
      (((𝟙 X, f), 𝟙 Z) : ((X,Y),Z) ⟶ ((X,Y'),Z))
  whisker_exchange := fun {P Q R} {_ _ _ _} f g => selectedV716Exchange P.val Q.val R.val f g
  pentagon := fun {P Q R S T} W X Y Z => congrArg CategoryTheory.Iso.hom
    (selectedV715Pentagon P.val Q.val R.val S.val T.val W X Y Z)
  triangle := fun {P Q R} X Y => congrArg CategoryTheory.Iso.hom
    (selectedV715Triangle P.val Q.val R.val X Y)

variable (P Q R : SelectedV716Vertex a b)

theorem selectedV716Hom : (P ⟶ Q) = SelectedV712Object P.val Q.val := rfl

theorem selectedV716Compose (X : P ⟶ Q) (Y : Q ⟶ R) :
    X ≫ Y = (selectedV714Compose P.val Q.val R.val).obj (X,Y) := rfl

theorem selectedV716Left (X : P ⟶ Q) {Y Y' : Q ⟶ R} (f : Y ⟶ Y') :
    Bicategory.whiskerLeft X f = (selectedV715Pre P.val Q.val R.val X).map f := rfl

theorem selectedV716Right {X X' : P ⟶ Q} (f : X ⟶ X') (Y : Q ⟶ R) :
    Bicategory.whiskerRight f Y = (selectedV715Post P.val Q.val R.val Y).map f := rfl

#print axioms SelectedV716Vertex
#print axioms selectedV716VertexEquiv
#print axioms selectedV716Natural
#print axioms selectedV716Exchange
#print axioms selectedV716LeftComp
#print axioms selectedV716RightComp
#print axioms selectedV716Bicategory
#print axioms selectedV716Hom
#print axioms selectedV716Compose
#print axioms selectedV716Left
#print axioms selectedV716Right
end
end KUOS.Architecture.QiC60SharedEdgeV716
