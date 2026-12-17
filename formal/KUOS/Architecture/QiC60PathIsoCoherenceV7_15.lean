import KUOS.Architecture.QiC60PathIsoHorizontalV7_14

/-! Unital and associative coherence for the face-supported total path diagram.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV714
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV711
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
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
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV679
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

variable (A B C D E : SelectedV688Vertex a b)

def selectedV715Unit : SelectedV712Object A A :=
  (selectedV713Comparison A A).obj (selectedV688Unit selectedV688GlobalH A)

def selectedV715Left :
    CategoryTheory.Prod.sectR (selectedV715Unit A) (SelectedV712Object A B) ⋙
      selectedV714Compose A A B ≅ 𝟭 (SelectedV712Object A B) := by
  apply selectedV714Lift A B
  intro s
  exact eqToIso (congrArg (fun F => selectedV712Eval A B s ⋙ F)
    (selectedV689LeftUnitFunctor (selectedV700Site s) (A := A) (B := B)))

def selectedV715Right :
    CategoryTheory.Prod.sectL (SelectedV712Object A B) (selectedV715Unit B) ⋙
      selectedV714Compose A B B ≅ 𝟭 (SelectedV712Object A B) := by
  apply selectedV714Lift A B
  intro s
  exact eqToIso (congrArg (fun F => selectedV712Eval A B s ⋙ F)
    (selectedV689RightUnitFunctor (selectedV700Site s) (A := A) (B := B)))

def selectedV715First :
    ((SelectedV712Object A B × SelectedV712Object B C) × SelectedV712Object C D) ⥤
      SelectedV712Object A D :=
  selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ selectedV714Compose A B C)
    (CategoryTheory.Prod.snd _ _) ⋙ selectedV714Compose A C D

def selectedV715Second :
    ((SelectedV712Object A B × SelectedV712Object B C) × SelectedV712Object C D) ⥤
      SelectedV712Object A D :=
  selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
    (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
      (CategoryTheory.Prod.snd _ _) ⋙ selectedV714Compose B C D) ⋙ selectedV714Compose A B D

def selectedV715Assoc : selectedV715First A B C D ≅ selectedV715Second A B C D := by
  apply selectedV714Lift A D
  intro s
  exact eqToIso (congrArg (fun F => selectedV700Pair
    (selectedV700Pair (selectedV712Eval A B s) (selectedV712Eval B C s))
    (selectedV712Eval C D s) ⋙ F)
    (selectedV690AssocFunctor (selectedV700Site s) (A := A) (B := B) (C := C) (D := D)))

theorem selectedV715Thin {X Y : SelectedV712Object A B} (i j : X ≅ Y) : i = j := by
  apply CategoryTheory.Iso.ext
  apply selectedV712Faithful A B
  intro s
  exact congrArg CategoryTheory.Iso.hom (selectedV710IsoExt s
    ((selectedV712Eval A B s).mapIso i) ((selectedV712Eval A B s).mapIso j))

def selectedV715Pre (X : SelectedV712Object A B) :
    SelectedV712Object B C ⥤ SelectedV712Object A C :=
  CategoryTheory.Prod.sectR X (SelectedV712Object B C) ⋙ selectedV714Compose A B C

def selectedV715Post (Y : SelectedV712Object B C) :
    SelectedV712Object A B ⥤ SelectedV712Object A C :=
  CategoryTheory.Prod.sectL (SelectedV712Object A B) Y ⋙ selectedV714Compose A B C

theorem selectedV715Triangle (X : SelectedV712Object A B) (Y : SelectedV712Object B C) :
    (selectedV715Assoc A B B C).app ((X, selectedV715Unit B), Y) ≪≫
      (selectedV715Pre A B C X).mapIso ((selectedV715Left B C).app Y) =
    (selectedV715Post A B C Y).mapIso ((selectedV715Right A B).app X) :=
  selectedV715Thin A C _ _

theorem selectedV715Pentagon (W : SelectedV712Object A B) (X : SelectedV712Object B C)
    (Y : SelectedV712Object C D) (Z : SelectedV712Object D E) :
    (selectedV715Post A D E Z).mapIso ((selectedV715Assoc A B C D).app ((W,X),Y)) ≪≫
      (selectedV715Assoc A B D E).app ((W,(selectedV714Compose B C D).obj (X,Y)),Z) ≪≫
      (selectedV715Pre A B E W).mapIso ((selectedV715Assoc B C D E).app ((X,Y),Z)) =
    (selectedV715Assoc A C D E).app (((selectedV714Compose A B C).obj (W,X),Y),Z) ≪≫
      (selectedV715Assoc A B C E).app ((W,X),(selectedV714Compose C D E).obj (Y,Z)) :=
  selectedV715Thin A E _ _

theorem selectedV715Interchange {X X' X'' : SelectedV712Object A B}
    {Y Y' Y'' : SelectedV712Object B C} (f : X ⟶ X') (g : Y ⟶ Y')
    (i : X' ⟶ X'') (j : Y' ⟶ Y'') :
    (selectedV714Compose A B C).map ((f ≫ i, g ≫ j) : (X,Y) ⟶ (X'',Y'')) =
      (selectedV714Compose A B C).map ((f,g) : (X,Y) ⟶ (X',Y')) ≫
      (selectedV714Compose A B C).map ((i,j) : (X',Y') ⟶ (X'',Y'')) :=
  (selectedV714Compose A B C).map_comp ((f,g) : (X,Y) ⟶ (X',Y'))
    ((i,j) : (X',Y') ⟶ (X'',Y''))

theorem selectedV715CompareLeft (X : SelectedV688Space selectedV688GlobalH A B) :
    (selectedV714Comparison A A B).app (selectedV688Unit selectedV688GlobalH A,X) ≪≫
      (selectedV715Left A B).app ((selectedV713Comparison A B).obj X) =
    (selectedV713Comparison A B).mapIso
      ((eqToIso (selectedV689LeftUnitFunctor selectedV688GlobalH (A := A) (B := B))).app X) :=
  selectedV715Thin A B _ _

theorem selectedV715CompareRight (X : SelectedV688Space selectedV688GlobalH A B) :
    (selectedV714Comparison A B B).app (X,selectedV688Unit selectedV688GlobalH B) ≪≫
      (selectedV715Right A B).app ((selectedV713Comparison A B).obj X) =
    (selectedV713Comparison A B).mapIso
      ((eqToIso (selectedV689RightUnitFunctor selectedV688GlobalH (A := A) (B := B))).app X) :=
  selectedV715Thin A B _ _

theorem selectedV715CompareAssoc (X : SelectedV688Space selectedV688GlobalH A B)
    (Y : SelectedV688Space selectedV688GlobalH B C)
    (Z : SelectedV688Space selectedV688GlobalH C D) :
    (selectedV714Comparison A C D).app
      ((selectedV688Compose selectedV688GlobalH A B C).obj (X,Y),Z) ≪≫
    (selectedV715Post A C D ((selectedV713Comparison C D).obj Z)).mapIso
      ((selectedV714Comparison A B C).app (X,Y)) ≪≫
    (selectedV715Assoc A B C D).app (((selectedV713Comparison A B).obj X,
      (selectedV713Comparison B C).obj Y),(selectedV713Comparison C D).obj Z) =
    (selectedV713Comparison A D).mapIso ((eqToIso (selectedV690AssocFunctor
      selectedV688GlobalH (A := A) (B := B) (C := C) (D := D))).app ((X,Y),Z)) ≪≫
    (selectedV714Comparison A B D).app
      (X,(selectedV688Compose selectedV688GlobalH B C D).obj (Y,Z)) ≪≫
    (selectedV715Pre A B D ((selectedV713Comparison A B).obj X)).mapIso
      ((selectedV714Comparison B C D).app (Y,Z)) :=
  selectedV715Thin A D _ _

#print axioms selectedV715Unit
#print axioms selectedV715Left
#print axioms selectedV715Right
#print axioms selectedV715First
#print axioms selectedV715Second
#print axioms selectedV715Assoc
#print axioms selectedV715Thin
#print axioms selectedV715Pre
#print axioms selectedV715Post
#print axioms selectedV715Triangle
#print axioms selectedV715Pentagon
#print axioms selectedV715Interchange
#print axioms selectedV715CompareLeft
#print axioms selectedV715CompareRight
#print axioms selectedV715CompareAssoc
end
end KUOS.Architecture.QiC60SharedEdgeV715
