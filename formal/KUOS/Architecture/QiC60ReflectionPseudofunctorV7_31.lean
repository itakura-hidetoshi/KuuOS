import KUOS.Architecture.QiC60HorizontalReflectionV7_30

/-! Bicategorical reflection and the obstruction to invertible identity-component cells.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV730
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV726
open KUOS.Architecture.QiC60SharedEdgeV725
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV724
open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}
variable (A B C D : SelectedV688Vertex a b)

theorem selectedV731CompareLeft (X : SelectedV721Object A B) :
    (selectedV730Horizontal A A B).app (selectedV725Unit A,X) ≪≫
      (selectedV717Post A A B ((selectedV728Reflection A B).obj X)).mapIso (selectedV730Unit A) ≪≫
      (selectedV717Left A B).app ((selectedV728Reflection A B).obj X) =
    (selectedV728Reflection A B).mapIso
      ((selectedV725Left A B).app X) :=
  selectedV717Thin A B _ _

theorem selectedV731CompareRight (X : SelectedV721Object A B) :
    (selectedV730Horizontal A B B).app (X,selectedV725Unit B) ≪≫
      (selectedV717Pre A B B ((selectedV728Reflection A B).obj X)).mapIso (selectedV730Unit B) ≪≫
      (selectedV717Right A B).app ((selectedV728Reflection A B).obj X) =
    (selectedV728Reflection A B).mapIso
      ((selectedV725Right A B).app X) :=
  selectedV717Thin A B _ _

theorem selectedV731CompareAssoc (X : SelectedV721Object A B)
    (Y : SelectedV721Object B C)
    (Z : SelectedV721Object C D) :
    (selectedV730Horizontal A C D).app
      ((selectedV724Compose A B C).obj (X,Y),Z) ≪≫
    (selectedV717Post A C D ((selectedV728Reflection C D).obj Z)).mapIso
      ((selectedV730Horizontal A B C).app (X,Y)) ≪≫
    (selectedV717Assoc A B C D).app (((selectedV728Reflection A B).obj X,
      (selectedV728Reflection B C).obj Y),(selectedV728Reflection C D).obj Z) =
    (selectedV728Reflection A D).mapIso ((selectedV725Assoc A B C D).app ((X,Y),Z)) ≪≫
    (selectedV730Horizontal A B D).app
      (X,(selectedV724Compose B C D).obj (Y,Z)) ≪≫
    (selectedV717Pre A B D ((selectedV728Reflection A B).obj X)).mapIso
      ((selectedV730Horizontal B C D).app (Y,Z)) :=
  selectedV717Thin A D _ _

theorem selectedV731MapLeft (X : SelectedV721Object A B) {Y Y' : SelectedV721Object B C}
    (g : Y ⟶ Y') :
    (selectedV728Reflection A C).map ((selectedV725Pre A B C X).map g) =
      ((selectedV730Horizontal A B C).app (X,Y)).hom ≫
      (selectedV717Pre A B C ((selectedV728Reflection A B).obj X)).map
        ((selectedV728Reflection B C).map g) ≫
      ((selectedV730Horizontal A B C).app (X,Y')).inv := by
  refine (selectedV716Natural (selectedV730Horizontal A B C)
    ((𝟙 X,g) : (X,Y) ⟶ (X,Y'))).trans ?_
  exact congrArg (fun i => ((selectedV730Horizontal A B C).app (X,Y)).hom ≫
    (selectedV717Comp A B C).map ((i,(selectedV728Reflection B C).map g) :
      ((selectedV728Reflection A B).obj X,(selectedV728Reflection B C).obj Y) ⟶
      ((selectedV728Reflection A B).obj X,(selectedV728Reflection B C).obj Y')) ≫
    ((selectedV730Horizontal A B C).app (X,Y')).inv) ((selectedV728Reflection A B).map_id X)

theorem selectedV731MapRight {X X' : SelectedV721Object A B} (f : X ⟶ X')
    (Y : SelectedV721Object B C) :
    (selectedV728Reflection A C).map ((selectedV725Post A B C Y).map f) =
      ((selectedV730Horizontal A B C).app (X,Y)).hom ≫
      (selectedV717Post A B C ((selectedV728Reflection B C).obj Y)).map
        ((selectedV728Reflection A B).map f) ≫
      ((selectedV730Horizontal A B C).app (X',Y)).inv := by
  have h := selectedV730Natural A B C ((f,𝟙 Y) : (X,Y) ⟶ (X',Y))
  have k := congrArg (fun i => i ≫ ((selectedV730Horizontal A B C).app (X',Y)).inv) h
  dsimp only at k
  rw [Category.assoc, Iso.hom_inv_id, Category.comp_id, Category.assoc] at k
  refine k.trans ?_
  exact congrArg (fun i => ((selectedV730Horizontal A B C).app (X,Y)).hom ≫
    (selectedV717Comp A B C).map (((selectedV728Reflection A B).map f,i) :
      ((selectedV728Reflection A B).obj X,(selectedV728Reflection B C).obj Y) ⟶
      ((selectedV728Reflection A B).obj X',(selectedV728Reflection B C).obj Y)) ≫
    ((selectedV730Horizontal A B C).app (X',Y)).inv) ((selectedV728Reflection B C).map_id Y)

def selectedV731Reflection (a b : Fin 9) :
    Pseudofunctor (SelectedV725Vertex a b) (SelectedV717Vertex a b) where
  toPrelaxFunctor := PrelaxFunctor.mkOfHomFunctors
    (fun P : SelectedV725Vertex a b => (⟨P.val⟩ : SelectedV717Vertex a b))
    (fun P Q => selectedV728Reflection P.val Q.val)
  mapId P := selectedV730Unit P.val
  mapComp := fun {P Q R} X Y => (selectedV730Horizontal P.val Q.val R.val).app (X,Y)
  map₂_whisker_left := fun {P Q R} X {_ _} g => selectedV731MapLeft P.val Q.val R.val X g
  map₂_whisker_right := fun {P Q R} {_ _} f Y => selectedV731MapRight P.val Q.val R.val f Y
  map₂_associator := fun {P Q R S} X Y Z => selectedV717Cancel
    (selectedV731CompareAssoc P.val Q.val R.val S.val X Y Z)
  map₂_left_unitor := fun {P Q} X =>
    congrArg CategoryTheory.Iso.hom (selectedV731CompareLeft P.val Q.val X).symm
  map₂_right_unitor := fun {P Q} X =>
    congrArg CategoryTheory.Iso.hom (selectedV731CompareRight P.val Q.val X).symm

theorem selectedV731Surjective (a b : Fin 9) :
    Function.Surjective (selectedV731Reflection a b).obj := by
  intro X
  exact ⟨⟨X.val⟩, rfl⟩

theorem selectedV731Local (P Q : SelectedV725Vertex a b) :
    (selectedV731Reflection a b).mapFunctor P Q =
      selectedV728Reflection P.val Q.val := rfl

def selectedV731Adjunction (P Q : SelectedV725Vertex a b) :
    (selectedV731Reflection a b).mapFunctor P Q ⊣
      (selectedV726Global a b).mapFunctor
        ((selectedV731Reflection a b).obj P) ((selectedV731Reflection a b).obj Q) :=
  selectedV728Adjunction P.val Q.val

theorem selectedV731Inverted (P Q : SelectedV725Vertex a b)
    {X Y : SelectedV721Object P.val Q.val} (f : X ⟶ Y) :
    IsIso (((selectedV731Reflection a b).mapFunctor P Q).map f) ↔
      ∀ F, IsIso (f.val (Site.face F)) :=
  selectedV730Inverted P.val Q.val f

/-- Even after inserting both unitors, an invertible cell with these endpoints
would give a forbidden return. This does not rule out other object components. -/
theorem selectedV731Obstruction :
    ∃ (P : SelectedV688Vertex 0 0) (X : SelectedV721Object P P),
      (∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
        selectedV720Weight P P X.family X.glue h q e = 1) ∧
      IsEmpty ((selectedV724Compose P P P).obj
        (selectedV725Unit P, (selectedV729Monad P P).obj X) ⟶
        (selectedV724Compose P P P).obj (X, selectedV725Unit P)) := by
  obtain ⟨P,X,h,z,_⟩ := selectedV729Closed
  exact ⟨P,X,h,⟨fun f => z.false (((selectedV725Left P P).app
    ((selectedV729Monad P P).obj X)).inv ≫ f ≫ ((selectedV725Right P P).app X).hom)⟩⟩

#print axioms selectedV731CompareLeft
#print axioms selectedV731CompareRight
#print axioms selectedV731CompareAssoc
#print axioms selectedV731MapLeft
#print axioms selectedV731MapRight
#print axioms selectedV731Reflection
#print axioms selectedV731Surjective
#print axioms selectedV731Local
#print axioms selectedV731Adjunction
#print axioms selectedV731Inverted
#print axioms selectedV731Obstruction
end
end KUOS.Architecture.QiC60SharedEdgeV731
