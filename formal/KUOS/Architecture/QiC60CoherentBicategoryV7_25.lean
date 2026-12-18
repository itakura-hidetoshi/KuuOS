import KUOS.Architecture.QiC60HorizontalDescentV7_24

/-! Bicategory of coherent path descent with directed comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV725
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
variable (A B C D E : SelectedV688Vertex a b)

theorem selectedV725Square {S : Type} [Category.{0} S] (t : Site)
    {F G : S ⥤ SelectedV688Space (selectedV700Site t) A B}
    (i : F ≅ G) {x y : S} (f : x ⟶ y)
    {P Q : SelectedV688Space (selectedV700Site t) A B}
    (a : P ⟶ Q) (p : P ≅ F.obj x) (q : Q ≅ G.obj x) :
    a ≫ q.hom ≫ G.map f = (p.hom ≫ F.map f) ≫ (i.app y).hom := by
  rw [← Category.assoc, Category.assoc p.hom]
  have h : F.map f ≫ (i.app y).hom = (i.app x).hom ≫ G.map f := i.hom.naturality f
  rw [h, ← Category.assoc p.hom]
  exact congrArg (fun w => w ≫ G.map f) (selectedV720Rigid A B t (a ≫ q.hom) (p ≪≫ i.app x))

def selectedV725Lift {S : Type} [Category.{0} S] (F G : S ⥤ SelectedV721Object A B)
    (i : ∀ (x : S) (s : Site), (F.obj x).family s ≅ (G.obj x).family s)
    (h : ∀ x, selectedV719Compatible A B (F.obj x).glue (G.obj x).glue
      (fun s => (i x s).hom))
    (k : ∀ {x y : S} (f : x ⟶ y) (s : Site),
      (F.map f).val s ≫ (i y s).hom = (i x s).hom ≫ (G.map f).val s) : F ≅ G := by
  let j (x : S) : F.obj x ⟶ G.obj x := ⟨fun s => (i x s).hom, h x⟩
  have hj (x : S) : IsIso (j x) := by
    apply (selectedV721Iso A B _).mpr
    intro s
    change IsIso (i x s).hom
    infer_instance
  exact NatIso.ofComponents (fun x => asIso (j x)) (by
    intro x y f
    exact selectedV721Faithful A B _ _ (k f))

def selectedV725Unit : SelectedV721Object A A :=
  selectedV721Object A A (selectedV715Unit A)

def selectedV725Left :
    CategoryTheory.Prod.sectR (selectedV725Unit A) (SelectedV721Object A B) ⋙
      selectedV724Compose A A B ≅ 𝟭 (SelectedV721Object A B) := by
  let i (s : Site) := eqToIso (selectedV689LeftUnitFunctor (selectedV700Site s) (A := A) (B := B))
  refine selectedV725Lift A B (CategoryTheory.Prod.sectR (selectedV725Unit A) (SelectedV721Object A B) ⋙
      selectedV724Compose A A B) (𝟭 (SelectedV721Object A B)) (fun X s => (i s).app (X.family s)) ?_ ?_
  · intro X s t h
    have z := selectedV725Square A B t (i t) (X.glue s t h)
      ((selectedV706Restrict A B h).map ((i s).app (X.family s)).hom)
      (selectedV724Align A A B h ((selectedV725Unit A).family s) (X.family s)) (Iso.refl _)
    rw [Iso.refl_hom, Category.id_comp] at z
    exact z
  · intro X Y f s
    exact (i s).hom.naturality (f.val s)

def selectedV725Right :
    CategoryTheory.Prod.sectL (SelectedV721Object A B) (selectedV725Unit B) ⋙
      selectedV724Compose A B B ≅ 𝟭 (SelectedV721Object A B) := by
  let i (s : Site) := eqToIso (selectedV689RightUnitFunctor (selectedV700Site s) (A := A) (B := B))
  refine selectedV725Lift A B (CategoryTheory.Prod.sectL (SelectedV721Object A B) (selectedV725Unit B) ⋙
      selectedV724Compose A B B) (𝟭 (SelectedV721Object A B)) (fun X s => (i s).app (X.family s)) ?_ ?_
  · intro X s t h
    have z := selectedV725Square A B t (i t) (X.glue s t h)
      ((selectedV706Restrict A B h).map ((i s).app (X.family s)).hom)
      (selectedV724Align A B B h (X.family s) ((selectedV725Unit B).family s)) (Iso.refl _)
    rw [Iso.refl_hom, Category.id_comp] at z
    exact z
  · intro X Y f s
    exact (i s).hom.naturality (f.val s)

def selectedV725First :
    ((SelectedV721Object A B × SelectedV721Object B C) × SelectedV721Object C D) ⥤
      SelectedV721Object A D :=
  selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ selectedV724Compose A B C)
    (CategoryTheory.Prod.snd _ _) ⋙ selectedV724Compose A C D

def selectedV725Second :
    ((SelectedV721Object A B × SelectedV721Object B C) × SelectedV721Object C D) ⥤
      SelectedV721Object A D :=
  selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.fst _ _)
    (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
      (CategoryTheory.Prod.snd _ _) ⋙ selectedV724Compose B C D) ⋙ selectedV724Compose A B D

def selectedV725Assoc : selectedV725First A B C D ≅ selectedV725Second A B C D := by

  let i (s : Site) := eqToIso (selectedV690AssocFunctor (selectedV700Site s)
    (A := A) (B := B) (C := C) (D := D))
  refine selectedV725Lift A D (selectedV725First A B C D) (selectedV725Second A B C D) (fun x s =>
    (i s).app ((x.1.1.family s,x.1.2.family s),x.2.family s)) ?_ ?_
  · rintro ⟨⟨X,Y⟩,Z⟩ s t h
    let f := X.glue s t h
    let g := Y.glue s t h
    let k := Z.glue s t h
    let L := selectedV724Align A B C h (X.family s) (Y.family s)
    let R := selectedV724Align B C D h (Y.family s) (Z.family s)
    let M := selectedV724Align A C D h (selectedV724Family A B C X Y s) (Z.family s)
    let N := selectedV724Align A B D h (X.family s) (selectedV724Family B C D Y Z s)
    let p := M ≪≫ (selectedV688Compose (selectedV700Site t) A C D).mapIso
      (L.prod (Iso.refl ((selectedV706Restrict C D h).obj (Z.family s))))
    let q := N ≪≫ (selectedV688Compose (selectedV700Site t) A B D).mapIso
      ((Iso.refl ((selectedV706Restrict A B h).obj (X.family s))).prod R)
    let w := (selectedV706Restrict A D h).map
      ((i s).app ((X.family s,Y.family s),Z.family s)).hom
    have hl : (selectedV724Object A C D (selectedV724Object A B C X Y) Z).glue s t h =
        p.hom ≫ (selectedV690Left (selectedV700Site t) A B C D).map
          (((f,g),k) : (((selectedV706Restrict A B h).obj (X.family s),(selectedV706Restrict B C h).obj (Y.family s)),(selectedV706Restrict C D h).obj (Z.family s)) ⟶ ((X.family t,Y.family t),Z.family t)) := by
      change M.hom ≫ selectedV689Horizontal (selectedV700Site t)
        (L.hom ≫ selectedV689Horizontal (selectedV700Site t) f g) k =
        (M.hom ≫ selectedV689Horizontal (selectedV700Site t) L.hom (𝟙 _)) ≫
          selectedV689Horizontal (selectedV700Site t) (selectedV689Horizontal (selectedV700Site t) f g) k
      rw [Category.assoc, ← selectedV689Interchange, Category.id_comp]
    have hr : (selectedV724Object A B D X (selectedV724Object B C D Y Z)).glue s t h =
        q.hom ≫ (selectedV690Right (selectedV700Site t) A B C D).map
          (((f,g),k) : (((selectedV706Restrict A B h).obj (X.family s),(selectedV706Restrict B C h).obj (Y.family s)),(selectedV706Restrict C D h).obj (Z.family s)) ⟶ ((X.family t,Y.family t),Z.family t)) := by
      change N.hom ≫ selectedV689Horizontal (selectedV700Site t)
        f (R.hom ≫ selectedV689Horizontal (selectedV700Site t) g k) =
        (N.hom ≫ selectedV689Horizontal (selectedV700Site t) (𝟙 _) R.hom) ≫
          selectedV689Horizontal (selectedV700Site t) f (selectedV689Horizontal (selectedV700Site t) g k)
      rw [Category.assoc, ← selectedV689Interchange, Category.id_comp]
    exact (congrArg (fun v => w ≫ v) hr).trans
      ((selectedV725Square A D t (i t) (((f,g),k) : (((selectedV706Restrict A B h).obj (X.family s),(selectedV706Restrict B C h).obj (Y.family s)),(selectedV706Restrict C D h).obj (Z.family s)) ⟶ ((X.family t,Y.family t),Z.family t)) w p q).trans
        (congrArg (fun v => v ≫ ((i t).app ((X.family t,Y.family t),Z.family t)).hom) hl.symm))
  · intro x y f s
    exact (i s).hom.naturality
      (((f.1.1.val s,f.1.2.val s),f.2.val s) : ((x.1.1.family s,x.1.2.family s),x.2.family s) ⟶ ((y.1.1.family s,y.1.2.family s),y.2.family s))

theorem selectedV725Thin {X Y : SelectedV721Object A B} (i j : X ≅ Y) : i = j := by
  apply CategoryTheory.Iso.ext
  apply selectedV721Faithful A B
  intro s
  exact congrArg CategoryTheory.Iso.hom (selectedV710IsoExt s
    ((selectedV721Eval A B s).mapIso i) ((selectedV721Eval A B s).mapIso j))

def selectedV725Pre (X : SelectedV721Object A B) :
    SelectedV721Object B C ⥤ SelectedV721Object A C :=
  CategoryTheory.Prod.sectR X (SelectedV721Object B C) ⋙ selectedV724Compose A B C

def selectedV725Post (Y : SelectedV721Object B C) :
    SelectedV721Object A B ⥤ SelectedV721Object A C :=
  CategoryTheory.Prod.sectL (SelectedV721Object A B) Y ⋙ selectedV724Compose A B C

theorem selectedV725Triangle (X : SelectedV721Object A B) (Y : SelectedV721Object B C) :
    (selectedV725Assoc A B B C).app ((X, selectedV725Unit B), Y) ≪≫
      (selectedV725Pre A B C X).mapIso ((selectedV725Left B C).app Y) =
    (selectedV725Post A B C Y).mapIso ((selectedV725Right A B).app X) :=
  selectedV725Thin A C _ _

theorem selectedV725Pentagon (W : SelectedV721Object A B) (X : SelectedV721Object B C)
    (Y : SelectedV721Object C D) (Z : SelectedV721Object D E) :
    (selectedV725Post A D E Z).mapIso ((selectedV725Assoc A B C D).app ((W,X),Y)) ≪≫
      (selectedV725Assoc A B D E).app ((W,(selectedV724Compose B C D).obj (X,Y)),Z) ≪≫
      (selectedV725Pre A B E W).mapIso ((selectedV725Assoc B C D E).app ((X,Y),Z)) =
    (selectedV725Assoc A C D E).app (((selectedV724Compose A B C).obj (W,X),Y),Z) ≪≫
      (selectedV725Assoc A B C E).app ((W,X),(selectedV724Compose C D E).obj (Y,Z)) :=
  selectedV725Thin A E _ _

theorem selectedV725Interchange {X X' X'' : SelectedV721Object A B}
    {Y Y' Y'' : SelectedV721Object B C} (f : X ⟶ X') (g : Y ⟶ Y')
    (i : X' ⟶ X'') (j : Y' ⟶ Y'') :
    (selectedV724Compose A B C).map ((f ≫ i, g ≫ j) : (X,Y) ⟶ (X'',Y'')) =
      (selectedV724Compose A B C).map ((f,g) : (X,Y) ⟶ (X',Y')) ≫
      (selectedV724Compose A B C).map ((i,j) : (X',Y') ⟶ (X'',Y'')) :=
  (selectedV724Compose A B C).map_comp ((f,g) : (X,Y) ⟶ (X',Y'))
    ((i,j) : (X',Y') ⟶ (X'',Y''))

structure SelectedV725Vertex (a b : Fin 9) where
  val : SelectedV688Vertex a b

def selectedV725VertexEquiv : SelectedV725Vertex a b ≃ SelectedV688Vertex a b where
  toFun := SelectedV725Vertex.val
  invFun x := ⟨x⟩
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV725Exchange {X X' : SelectedV721Object A B}
    {Y Y' : SelectedV721Object B C} (f : X ⟶ X') (g : Y ⟶ Y') :
    (selectedV725Pre A B C X).map g ≫ (selectedV725Post A B C Y').map f =
    (selectedV725Post A B C Y).map f ≫ (selectedV725Pre A B C X').map g := by
  have l := selectedV725Interchange A B C (𝟙 X) g f (𝟙 Y')
  have r := selectedV725Interchange A B C f (𝟙 Y) (𝟙 X') g
  simp only [Category.id_comp, Category.comp_id] at l r
  exact l.symm.trans r

theorem selectedV725LeftComp (X : SelectedV721Object A B) (Y : SelectedV721Object B C)
    {Z Z' : SelectedV721Object C D} (f : Z ⟶ Z') :
    (selectedV725Pre A C D ((selectedV724Compose A B C).obj (X,Y))).map f =
      ((selectedV725Assoc A B C D).app ((X,Y),Z)).hom ≫
      (selectedV725Pre A B D X).map ((selectedV725Pre B C D Y).map f) ≫
      ((selectedV725Assoc A B C D).app ((X,Y),Z')).inv := by
  refine Eq.trans ?_ (selectedV716Natural (selectedV725Assoc A B C D)
    (((𝟙 X, 𝟙 Y), f) : ((X,Y),Z) ⟶ ((X,Y),Z')))
  exact congrArg (fun i => (selectedV724Compose A C D).map
    ((i,f) : ((selectedV724Compose A B C).obj (X,Y),Z) ⟶
      ((selectedV724Compose A B C).obj (X,Y),Z'))) ((selectedV724Compose A B C).map_id (X,Y)).symm

theorem selectedV725RightComp {X X' : SelectedV721Object A B} (f : X ⟶ X')
    (Y : SelectedV721Object B C) (Z : SelectedV721Object C D) :
    (selectedV725Post A B D ((selectedV724Compose B C D).obj (Y,Z))).map f =
      ((selectedV725Assoc A B C D).app ((X,Y),Z)).inv ≫
      (selectedV725Post A C D Z).map ((selectedV725Post A B C Y).map f) ≫
      ((selectedV725Assoc A B C D).app ((X',Y),Z)).hom := by
  refine Eq.trans ?_ (selectedV716Natural (selectedV725Assoc A B C D).symm
    (((f, 𝟙 Y), 𝟙 Z) : ((X,Y),Z) ⟶ ((X',Y),Z)))
  exact congrArg (fun i => (selectedV724Compose A B D).map
    ((f,i) : (X,(selectedV724Compose B C D).obj (Y,Z)) ⟶
      (X',(selectedV724Compose B C D).obj (Y,Z)))) ((selectedV724Compose B C D).map_id (Y,Z)).symm

instance selectedV725Bicategory : Bicategory.{0,0} (SelectedV725Vertex a b) where
  Hom P Q := SelectedV721Object P.val Q.val
  id P := selectedV725Unit P.val
  comp := fun {P Q R} X Y => (selectedV724Compose P.val Q.val R.val).obj (X,Y)
  homCategory P Q := selectedV721Category P.val Q.val
  whiskerLeft := fun {P Q R} X {_ _} f => (selectedV725Pre P.val Q.val R.val X).map f
  whiskerRight := fun {P Q R} {_ _} f Y => (selectedV725Post P.val Q.val R.val Y).map f
  associator := fun {P Q R S} X Y Z => (selectedV725Assoc P.val Q.val R.val S.val).app ((X,Y),Z)
  leftUnitor := fun {P Q} X => (selectedV725Left P.val Q.val).app X
  rightUnitor := fun {P Q} X => (selectedV725Right P.val Q.val).app X
  whiskerLeft_id := fun {P Q R} X Y => (selectedV725Pre P.val Q.val R.val X).map_id Y
  whiskerLeft_comp := fun {P Q R} X {_ _ _} f g => (selectedV725Pre P.val Q.val R.val X).map_comp f g
  id_whiskerLeft := fun {P Q} {_ _} f => selectedV716Natural (selectedV725Left P.val Q.val) f
  comp_whiskerLeft := fun {P Q R S} X Y {_ _} f => selectedV725LeftComp P.val Q.val R.val S.val X Y f
  id_whiskerRight := fun {P Q R} X Y => (selectedV725Post P.val Q.val R.val Y).map_id X
  comp_whiskerRight := fun {P Q R} {_ _ _} f g Y => (selectedV725Post P.val Q.val R.val Y).map_comp f g
  whiskerRight_id := fun {P Q} {_ _} f => selectedV716Natural (selectedV725Right P.val Q.val) f
  whiskerRight_comp := fun {P Q R S} {_ _} f Y Z => selectedV725RightComp P.val Q.val R.val S.val f Y Z
  whisker_assoc := fun {P Q R S} X {Y Y'} f Z =>
    selectedV716Natural (selectedV725Assoc P.val Q.val R.val S.val)
      (((𝟙 X, f), 𝟙 Z) : ((X,Y),Z) ⟶ ((X,Y'),Z))
  whisker_exchange := fun {P Q R} {_ _ _ _} f g => selectedV725Exchange P.val Q.val R.val f g
  pentagon := fun {P Q R S T} W X Y Z => congrArg CategoryTheory.Iso.hom
    (selectedV725Pentagon P.val Q.val R.val S.val T.val W X Y Z)
  triangle := fun {P Q R} X Y => congrArg CategoryTheory.Iso.hom
    (selectedV725Triangle P.val Q.val R.val X Y)


#print axioms selectedV725Square
#print axioms selectedV725Lift
#print axioms selectedV725Unit
#print axioms selectedV725Left
#print axioms selectedV725Right
#print axioms selectedV725First
#print axioms selectedV725Second
#print axioms selectedV725Assoc
#print axioms selectedV725Thin
#print axioms selectedV725Pre
#print axioms selectedV725Post
#print axioms selectedV725Triangle
#print axioms selectedV725Pentagon
#print axioms selectedV725Interchange
#print axioms SelectedV725Vertex
#print axioms selectedV725VertexEquiv
#print axioms selectedV725Exchange
#print axioms selectedV725LeftComp
#print axioms selectedV725RightComp
#print axioms selectedV725Bicategory
end
end KUOS.Architecture.QiC60SharedEdgeV725
