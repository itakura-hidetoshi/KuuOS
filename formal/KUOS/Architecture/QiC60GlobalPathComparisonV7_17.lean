import KUOS.Architecture.QiC60PathIsoBicategoryV7_16
import KUOS.Architecture.QiC60GenuineStrictPathStructureV6_91
import Mathlib.CategoryTheory.Bicategory.Functor.Pseudofunctor

/-! Global paths and comparison with isomorphism descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV717
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV716
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}

variable (A B C D E : SelectedV688Vertex a b)


structure SelectedV717Vertex (a b : Fin 9) where
  val : SelectedV688Vertex a b

abbrev SelectedV717Hom := SelectedV688Space selectedV688GlobalH A B

abbrev selectedV717Comp :
    (SelectedV717Hom A B × SelectedV717Hom B C) ⥤ SelectedV717Hom A C :=
  (selectedV691Global a b).comp A B C

abbrev selectedV717Unit : SelectedV717Hom A A := (selectedV691Global a b).unit A

def selectedV717Left := eqToIso ((selectedV691Global a b).leftUnit A B)

def selectedV717Right := eqToIso ((selectedV691Global a b).rightUnit A B)

def selectedV717Assoc := eqToIso ((selectedV691Global a b).assoc A B C D)

theorem selectedV717Thin {X Y : SelectedV717Hom A B} (i j : X ≅ Y) : i = j := by
  apply CategoryTheory.Iso.ext
  apply (selectedV713Hom A B X Y).injective
  exact congrArg CategoryTheory.Iso.hom (selectedV715Thin A B
    ((selectedV713Comparison A B).mapIso i) ((selectedV713Comparison A B).mapIso j))

def selectedV717Pre (X : SelectedV717Hom A B) :
    SelectedV717Hom B C ⥤ SelectedV717Hom A C :=
  CategoryTheory.Prod.sectR X (SelectedV717Hom B C) ⋙ selectedV717Comp A B C

def selectedV717Post (Y : SelectedV717Hom B C) :
    SelectedV717Hom A B ⥤ SelectedV717Hom A C :=
  CategoryTheory.Prod.sectL (SelectedV717Hom A B) Y ⋙ selectedV717Comp A B C

theorem selectedV717Triangle (X : SelectedV717Hom A B) (Y : SelectedV717Hom B C) :
    (selectedV717Assoc A B B C).app ((X, selectedV717Unit B), Y) ≪≫
      (selectedV717Pre A B C X).mapIso ((selectedV717Left B C).app Y) =
    (selectedV717Post A B C Y).mapIso ((selectedV717Right A B).app X) :=
  selectedV717Thin A C _ _

theorem selectedV717Pentagon (W : SelectedV717Hom A B) (X : SelectedV717Hom B C)
    (Y : SelectedV717Hom C D) (Z : SelectedV717Hom D E) :
    (selectedV717Post A D E Z).mapIso ((selectedV717Assoc A B C D).app ((W,X),Y)) ≪≫
      (selectedV717Assoc A B D E).app ((W,(selectedV717Comp B C D).obj (X,Y)),Z) ≪≫
      (selectedV717Pre A B E W).mapIso ((selectedV717Assoc B C D E).app ((X,Y),Z)) =
    (selectedV717Assoc A C D E).app (((selectedV717Comp A B C).obj (W,X),Y),Z) ≪≫
      (selectedV717Assoc A B C E).app ((W,X),(selectedV717Comp C D E).obj (Y,Z)) :=
  selectedV717Thin A E _ _

theorem selectedV717Exchange {X X' : SelectedV717Hom A B}
    {Y Y' : SelectedV717Hom B C} (f : X ⟶ X') (g : Y ⟶ Y') :
    (selectedV717Pre A B C X).map g ≫ (selectedV717Post A B C Y').map f =
    (selectedV717Post A B C Y).map f ≫ (selectedV717Pre A B C X').map g := by
  have l := selectedV691Interchange (selectedV691Global a b) (A := A) (B := B) (C := C)
    (𝟙 X) f g (𝟙 Y')
  have r := selectedV691Interchange (selectedV691Global a b) (A := A) (B := B) (C := C)
    f (𝟙 X') (𝟙 Y) g
  simp only [Category.id_comp, Category.comp_id] at l r
  exact l.symm.trans r

theorem selectedV717LeftComp (X : SelectedV717Hom A B) (Y : SelectedV717Hom B C)
    {Z Z' : SelectedV717Hom C D} (f : Z ⟶ Z') :
    (selectedV717Pre A C D ((selectedV717Comp A B C).obj (X,Y))).map f =
      ((selectedV717Assoc A B C D).app ((X,Y),Z)).hom ≫
      (selectedV717Pre A B D X).map ((selectedV717Pre B C D Y).map f) ≫
      ((selectedV717Assoc A B C D).app ((X,Y),Z')).inv := by
  refine Eq.trans ?_ (selectedV716Natural (selectedV717Assoc A B C D)
    (((𝟙 X, 𝟙 Y), f) : ((X,Y),Z) ⟶ ((X,Y),Z')))
  exact congrArg (fun i => (selectedV717Comp A C D).map
    ((i,f) : ((selectedV717Comp A B C).obj (X,Y),Z) ⟶
      ((selectedV717Comp A B C).obj (X,Y),Z'))) ((selectedV717Comp A B C).map_id (X,Y)).symm

theorem selectedV717RightComp {X X' : SelectedV717Hom A B} (f : X ⟶ X')
    (Y : SelectedV717Hom B C) (Z : SelectedV717Hom C D) :
    (selectedV717Post A B D ((selectedV717Comp B C D).obj (Y,Z))).map f =
      ((selectedV717Assoc A B C D).app ((X,Y),Z)).inv ≫
      (selectedV717Post A C D Z).map ((selectedV717Post A B C Y).map f) ≫
      ((selectedV717Assoc A B C D).app ((X',Y),Z)).hom := by
  refine Eq.trans ?_ (selectedV716Natural (selectedV717Assoc A B C D).symm
    (((f, 𝟙 Y), 𝟙 Z) : ((X,Y),Z) ⟶ ((X',Y),Z)))
  exact congrArg (fun i => (selectedV717Comp A B D).map
    ((f,i) : (X,(selectedV717Comp B C D).obj (Y,Z)) ⟶
      (X',(selectedV717Comp B C D).obj (Y,Z)))) ((selectedV717Comp B C D).map_id (Y,Z)).symm

instance selectedV717Bicategory : Bicategory.{0,0} (SelectedV717Vertex a b) where
  Hom P Q := SelectedV717Hom P.val Q.val
  id P := selectedV717Unit P.val
  comp := fun {P Q R} X Y => (selectedV717Comp P.val Q.val R.val).obj (X,Y)
  homCategory P Q := inferInstanceAs (Category.{0} (SelectedV717Hom P.val Q.val))
  whiskerLeft := fun {P Q R} X {_ _} f => (selectedV717Pre P.val Q.val R.val X).map f
  whiskerRight := fun {P Q R} {_ _} f Y => (selectedV717Post P.val Q.val R.val Y).map f
  associator := fun {P Q R S} X Y Z => (selectedV717Assoc P.val Q.val R.val S.val).app ((X,Y),Z)
  leftUnitor := fun {P Q} X => (selectedV717Left P.val Q.val).app X
  rightUnitor := fun {P Q} X => (selectedV717Right P.val Q.val).app X
  whiskerLeft_id := fun {P Q R} X Y => (selectedV717Pre P.val Q.val R.val X).map_id Y
  whiskerLeft_comp := fun {P Q R} X {_ _ _} f g => (selectedV717Pre P.val Q.val R.val X).map_comp f g
  id_whiskerLeft := fun {P Q} {_ _} f => selectedV716Natural (selectedV717Left P.val Q.val) f
  comp_whiskerLeft := fun {P Q R S} X Y {_ _} f => selectedV717LeftComp P.val Q.val R.val S.val X Y f
  id_whiskerRight := fun {P Q R} X Y => (selectedV717Post P.val Q.val R.val Y).map_id X
  comp_whiskerRight := fun {P Q R} {_ _ _} f g Y => (selectedV717Post P.val Q.val R.val Y).map_comp f g
  whiskerRight_id := fun {P Q} {_ _} f => selectedV716Natural (selectedV717Right P.val Q.val) f
  whiskerRight_comp := fun {P Q R S} {_ _} f Y Z => selectedV717RightComp P.val Q.val R.val S.val f Y Z
  whisker_assoc := fun {P Q R S} X {Y Y'} f Z =>
    selectedV716Natural (selectedV717Assoc P.val Q.val R.val S.val)
      (((𝟙 X, f), 𝟙 Z) : ((X,Y),Z) ⟶ ((X,Y'),Z))
  whisker_exchange := fun {P Q R} {_ _ _ _} f g => selectedV717Exchange P.val Q.val R.val f g
  pentagon := fun {P Q R S T} W X Y Z => congrArg CategoryTheory.Iso.hom
    (selectedV717Pentagon P.val Q.val R.val S.val T.val W X Y Z)
  triangle := fun {P Q R} X Y => congrArg CategoryTheory.Iso.hom
    (selectedV717Triangle P.val Q.val R.val X Y)


theorem selectedV717Cancel {T : Type} [Category.{0} T] {U V W X Y Z : T}
    {i : U ≅ V} {j : V ≅ W} {k : W ≅ Z} {l : U ≅ X} {m : X ≅ Y} {n : Y ≅ Z}
    (h : i ≪≫ j ≪≫ k = l ≪≫ m ≪≫ n) :
    l.hom = i.hom ≫ j.hom ≫ k.hom ≫ n.inv ≫ m.inv := by
  have e : i.hom ≫ j.hom ≫ k.hom = l.hom ≫ m.hom ≫ n.hom :=
    congrArg CategoryTheory.Iso.hom h
  have t := congrArg (fun f : U ⟶ Z => f ≫ n.inv ≫ m.inv) e
  simp only [Category.assoc, Iso.hom_inv_id_assoc, Iso.hom_inv_id, Category.comp_id] at t
  exact t.symm

theorem selectedV717MapLeft (X : SelectedV717Hom A B) {Y Y' : SelectedV717Hom B C}
    (g : Y ⟶ Y') :
    (selectedV713Comparison A C).map ((selectedV717Pre A B C X).map g) =
      ((selectedV714Comparison A B C).app (X,Y)).hom ≫
      (selectedV715Pre A B C ((selectedV713Comparison A B).obj X)).map
        ((selectedV713Comparison B C).map g) ≫
      ((selectedV714Comparison A B C).app (X,Y')).inv := by
  refine (selectedV716Natural (selectedV714Comparison A B C)
    ((𝟙 X,g) : (X,Y) ⟶ (X,Y'))).trans ?_
  exact congrArg (fun i => ((selectedV714Comparison A B C).app (X,Y)).hom ≫
    (selectedV714Compose A B C).map ((i,(selectedV713Comparison B C).map g) :
      ((selectedV713Comparison A B).obj X,(selectedV713Comparison B C).obj Y) ⟶
      ((selectedV713Comparison A B).obj X,(selectedV713Comparison B C).obj Y')) ≫
    ((selectedV714Comparison A B C).app (X,Y')).inv) ((selectedV713Comparison A B).map_id X)

theorem selectedV717MapRight {X X' : SelectedV717Hom A B} (f : X ⟶ X')
    (Y : SelectedV717Hom B C) :
    (selectedV713Comparison A C).map ((selectedV717Post A B C Y).map f) =
      ((selectedV714Comparison A B C).app (X,Y)).hom ≫
      (selectedV715Post A B C ((selectedV713Comparison B C).obj Y)).map
        ((selectedV713Comparison A B).map f) ≫
      ((selectedV714Comparison A B C).app (X',Y)).inv := by
  refine (selectedV716Natural (selectedV714Comparison A B C)
    ((f,𝟙 Y) : (X,Y) ⟶ (X',Y))).trans ?_
  exact congrArg (fun i => ((selectedV714Comparison A B C).app (X,Y)).hom ≫
    (selectedV714Compose A B C).map (((selectedV713Comparison A B).map f,i) :
      ((selectedV713Comparison A B).obj X,(selectedV713Comparison B C).obj Y) ⟶
      ((selectedV713Comparison A B).obj X',(selectedV713Comparison B C).obj Y)) ≫
    ((selectedV714Comparison A B C).app (X',Y)).inv) ((selectedV713Comparison B C).map_id Y)

def selectedV717Comparison (a b : Fin 9) :
    Pseudofunctor (SelectedV717Vertex a b) (SelectedV716Vertex a b) where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun P : SelectedV717Vertex a b => (⟨P.val⟩ : SelectedV716Vertex a b))
    (fun P Q => selectedV713Comparison P.val Q.val)
  mapId _ := Iso.refl _
  mapComp := fun {P Q R} X Y => (selectedV714Comparison P.val Q.val R.val).app (X,Y)
  map₂_whisker_left := fun {P Q R} X {_ _} g => selectedV717MapLeft P.val Q.val R.val X g
  map₂_whisker_right := fun {P Q R} {_ _} f Y => selectedV717MapRight P.val Q.val R.val f Y
  map₂_associator := fun {P Q R S} X Y Z => selectedV717Cancel
    (selectedV715CompareAssoc P.val Q.val R.val S.val X Y Z)
  map₂_left_unitor := by
    intro P Q X
    have h := congrArg CategoryTheory.Iso.hom (selectedV715CompareLeft P.val Q.val X).symm
    exact h.trans (congrArg (fun i =>
      ((selectedV714Comparison P.val P.val Q.val).app (selectedV717Unit P.val,X)).hom ≫ i)
      ((Category.id_comp _).symm.trans (congrArg (fun t => t ≫
        ((selectedV715Left P.val Q.val).app ((selectedV713Comparison P.val Q.val).obj X)).hom)
        ((selectedV715Post P.val P.val Q.val ((selectedV713Comparison P.val Q.val).obj X)).map_id
          (selectedV715Unit P.val)).symm)))
  map₂_right_unitor := by
    intro P Q X
    have h := congrArg CategoryTheory.Iso.hom (selectedV715CompareRight P.val Q.val X).symm
    exact h.trans (congrArg (fun i =>
      ((selectedV714Comparison P.val Q.val Q.val).app (X,selectedV717Unit Q.val)).hom ≫ i)
      ((Category.id_comp _).symm.trans (congrArg (fun t => t ≫
        ((selectedV715Right P.val Q.val).app ((selectedV713Comparison P.val Q.val).obj X)).hom)
        ((selectedV715Pre P.val Q.val Q.val ((selectedV713Comparison P.val Q.val).obj X)).map_id
          (selectedV715Unit Q.val)).symm)))

theorem selectedV717Surjective (a b : Fin 9) :
    Function.Surjective (selectedV717Comparison a b).obj := by
  intro X
  exact ⟨⟨X.val⟩, rfl⟩

theorem selectedV717Local (P Q : SelectedV717Vertex a b) :
    (selectedV717Comparison a b).mapFunctor P Q =
      (selectedV713Equivalence P.val Q.val).functor := rfl

theorem selectedV717LocalEquivalence (P Q : SelectedV717Vertex a b) :
    ((selectedV717Comparison a b).mapFunctor P Q).IsEquivalence := by
  rw [selectedV717Local]
  infer_instance

#print axioms SelectedV717Vertex
#print axioms SelectedV717Hom
#print axioms selectedV717Comp
#print axioms selectedV717Unit
#print axioms selectedV717Left
#print axioms selectedV717Right
#print axioms selectedV717Assoc
#print axioms selectedV717Thin
#print axioms selectedV717Pre
#print axioms selectedV717Post
#print axioms selectedV717Triangle
#print axioms selectedV717Pentagon
#print axioms selectedV717Exchange
#print axioms selectedV717LeftComp
#print axioms selectedV717RightComp
#print axioms selectedV717Bicategory
#print axioms selectedV717Cancel
#print axioms selectedV717MapLeft
#print axioms selectedV717MapRight
#print axioms selectedV717Comparison
#print axioms selectedV717Surjective
#print axioms selectedV717Local
#print axioms selectedV717LocalEquivalence
end
end KUOS.Architecture.QiC60SharedEdgeV717
