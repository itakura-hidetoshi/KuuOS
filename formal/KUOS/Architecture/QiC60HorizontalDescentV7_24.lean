import KUOS.Architecture.QiC60DirectedFramesV7_23

/-! Horizontal composition of coherent, possibly noninvertible comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV724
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
variable (A B C : SelectedV688Vertex a b)
variable {s t u : Site}

def selectedV724Align (h : s ≤ t)
    (X : SelectedV688Space (selectedV700Site s) A B)
    (Y : SelectedV688Space (selectedV700Site s) B C) :=
  (eqToIso (selectedV709Restrict A B C h)).app (X,Y)

theorem selectedV724Slide (h : s ≤ t)
    {X X' : SelectedV688Space (selectedV700Site s) A B}
    {Y Y' : SelectedV688Space (selectedV700Site s) B C}
    {L : SelectedV688Space (selectedV700Site t) A B}
    {M : SelectedV688Space (selectedV700Site t) B C}
    (f : X ⟶ X') (g : Y ⟶ Y')
    (l : (selectedV706Restrict A B h).obj X' ⟶ L)
    (m : (selectedV706Restrict B C h).obj Y' ⟶ M) :
    (selectedV706Restrict A C h).map (selectedV689Horizontal (selectedV700Site s) f g) ≫
      (selectedV724Align A B C h X' Y').hom ≫ selectedV689Horizontal (selectedV700Site t) l m =
    (selectedV724Align A B C h X Y).hom ≫ selectedV689Horizontal (selectedV700Site t)
      ((selectedV706Restrict A B h).map f ≫ l) ((selectedV706Restrict B C h).map g ≫ m) := by
  rw [selectedV689Interchange, ← Category.assoc, ← Category.assoc]
  exact congrArg (fun w => w ≫ selectedV689Horizontal (selectedV700Site t) l m)
    ((eqToIso (selectedV709Restrict A B C h)).hom.naturality ((f,g) : (X,Y) ⟶ (X',Y')))

variable (X : SelectedV721Object A B) (Y : SelectedV721Object B C)

def selectedV724Family : selectedV707Family A C :=
  fun i => (selectedV688Compose (selectedV700Site i) A B C).obj (X.family i,Y.family i)

def selectedV724Glue : selectedV719Data A C (selectedV724Family A B C X Y) :=
  fun i j h => (selectedV724Align A B C h (X.family i) (Y.family i)).hom ≫
    selectedV689Horizontal (selectedV700Site j) (X.glue i j h) (Y.glue i j h)

theorem selectedV724Coherent :
    selectedV720Cocycle A C (selectedV724Family A B C X Y) (selectedV724Glue A B C X Y) := by
  intro i j k h l
  unfold selectedV724Glue
  rw [Functor.map_comp, Category.assoc, selectedV724Slide,
    X.coherent i j k h l, Y.coherent i j k h l, selectedV689Interchange]
  let z := selectedV720Transport A C (selectedV724Family A B C X Y) h l ≪≫
    selectedV724Align A B C (le_trans h l) (X.family i) (Y.family i)
  rw [← Category.assoc, ← Category.assoc, ← Category.assoc]
  exact congrArg (fun w => w ≫ selectedV689Horizontal (selectedV700Site k)
    (X.glue i k (le_trans h l)) (Y.glue i k (le_trans h l)))
    (selectedV720Rigid A C k _ z)

def selectedV724Object : SelectedV721Object A C where
  family := selectedV724Family A B C X Y
  glue := selectedV724Glue A B C X Y
  coherent := selectedV724Coherent A B C X Y

theorem selectedV724Compatible {x y : SelectedV721Object A B × SelectedV721Object B C}
    (f : x ⟶ y) :
    selectedV719Compatible A C (X := selectedV724Family A B C x.1 x.2)
      (Y := selectedV724Family A B C y.1 y.2)
      (selectedV724Glue A B C x.1 x.2) (selectedV724Glue A B C y.1 y.2)
      (fun i => selectedV689Horizontal (selectedV700Site i) (f.1.val i) (f.2.val i)) := by
  intro i j h
  unfold selectedV724Glue
  rw [selectedV724Slide, f.1.property i j h, f.2.property i j h,
    selectedV689Interchange, Category.assoc]

def selectedV724Compose :
    (SelectedV721Object A B × SelectedV721Object B C) ⥤ SelectedV721Object A C where
  obj x := selectedV724Object A B C x.1 x.2
  map f := ⟨fun i => selectedV689Horizontal (selectedV700Site i) (f.1.val i) (f.2.val i),
    selectedV724Compatible A B C f⟩
  map_id x := by
    apply Subtype.ext
    funext i
    exact (selectedV688Compose (selectedV700Site i) A B C).map_id (x.1.family i,x.2.family i)
  map_comp f g := by
    apply Subtype.ext
    funext i
    exact selectedV689Interchange (selectedV700Site i) (f.1.val i) (g.1.val i)
      (f.2.val i) (g.2.val i)

theorem selectedV724Eval (i : Site) :
    selectedV724Compose A B C ⋙ selectedV721Eval A C i =
    selectedV700Pair (selectedV721Eval A B i) (selectedV721Eval B C i) ⋙
      selectedV688Compose (selectedV700Site i) A B C := by
  apply CategoryTheory.Functor.hext
  · intro x
    rfl
  · intro x y f
    rfl

theorem selectedV724Weight (h : s ≤ t) (q : SelectedV623Over t) (e : Edge) :
    selectedV720Weight A C (selectedV724Object A B C X Y).family
      (selectedV724Object A B C X Y).glue h q e =
    selectedV720Weight A B X.family X.glue h q e +
      selectedV720Weight B C Y.family Y.glue h q e := by
  let i := selectedV724Align A B C h (X.family s) (Y.family s)
  exact (selectedV718Vertical A C t i.hom (selectedV689Horizontal (selectedV700Site t)
    (X.glue s t h) (Y.glue s t h)) q e).trans (by
      rw [(selectedV718Classification A C t i.hom).mp (by infer_instance) q e, Nat.zero_add]
      exact selectedV718Add A B C t (X.glue s t h) (Y.glue s t h) q e)

theorem selectedV724Zero :
    selectedV720Zero A C (selectedV724Object A B C X Y).family
      (selectedV724Object A B C X Y).glue ↔
    selectedV720Zero A B X.family X.glue ∧ selectedV720Zero B C Y.family Y.glue := by
  constructor
  · intro z
    constructor
    · intro i j h q e
      have k := (selectedV724Weight A B C X Y h q e).symm.trans (z i j h q e)
      omega
    · intro i j h q e
      have k := (selectedV724Weight A B C X Y h q e).symm.trans (z i j h q e)
      omega
  · rintro ⟨x,y⟩ i j h q e
    rw [selectedV724Weight, x i j h q e, y i j h q e]

theorem selectedV724Frames :
    (∃ U, Nonempty (selectedV710Frame A C (selectedV724Object A B C X Y).family U)) ↔
    (∃ V, Nonempty (selectedV710Frame A B X.family V)) ∧
      (∃ W, Nonempty (selectedV710Frame B C Y.family W)) :=
  (selectedV720Frame A C _ (selectedV724Object A B C X Y).glue).symm.trans
    ((selectedV724Zero A B C X Y).trans (and_congr (selectedV720Frame A B X.family X.glue)
      (selectedV720Frame B C Y.family Y.glue)))

theorem selectedV724MapWeight {x y : SelectedV721Object A B × SelectedV721Object B C}
    (f : x ⟶ y) (i : Site) (q : SelectedV623Over i) (e : Edge) :
    selectedV718Weight A C i (((selectedV724Compose A B C).map f).val i) q e =
      selectedV718Weight A B i (f.1.val i) q e + selectedV718Weight B C i (f.2.val i) q e :=
  selectedV718Add A B C i (f.1.val i) (f.2.val i) q e

def selectedV724Include :
    selectedV714Compose A B C ⋙ selectedV721Include A C ≅
      selectedV700Pair (selectedV721Include A B) (selectedV721Include B C) ⋙
        selectedV724Compose A B C := by
  let j (x : SelectedV712Object A B × SelectedV712Object B C) :
      (selectedV721Include A C).obj ((selectedV714Compose A B C).obj x) ⟶
      selectedV724Object A B C (selectedV721Object A B x.1) (selectedV721Object B C x.2) :=
    ⟨fun _ => 𝟙 _, by
      intro i k h
      rw [CategoryTheory.Functor.map_id, Category.id_comp, Category.comp_id]
      exact selectedV720Rigid A C k _ ((selectedV714Object A B C x).glue i k h)⟩
  have hj (x : SelectedV712Object A B × SelectedV712Object B C) : IsIso (j x) := by
    apply (selectedV721Iso A C _).mpr
    intro i
    change IsIso (𝟙 ((selectedV714Object A B C x).family i))
    infer_instance
  exact NatIso.ofComponents (fun x => asIso (j x)) (by
    intro x y f
    apply selectedV721Faithful A C
    intro i
    exact (Category.comp_id ((selectedV714Local A B C i).map f)).trans
      (Category.id_comp _).symm)

def selectedV724Frame {U : SelectedV688Space selectedV688GlobalH A B}
    {V : SelectedV688Space selectedV688GlobalH B C}
    (r : (selectedV722Comparison A B).obj U ⟶ X)
    (l : (selectedV722Comparison B C).obj V ⟶ Y) :
    (selectedV722Comparison A C).obj ((selectedV688Compose selectedV688GlobalH A B C).obj (U,V)) ⟶
      selectedV724Object A B C X Y :=
  (selectedV721Include A C).map ((selectedV714Comparison A B C).hom.app (U,V)) ≫
    (selectedV724Include A B C).hom.app ((selectedV713Comparison A B).obj U,
      (selectedV713Comparison B C).obj V) ≫
    (selectedV724Compose A B C).map ((r,l) :
      ((selectedV722Comparison A B).obj U,(selectedV722Comparison B C).obj V) ⟶ (X,Y))

#print axioms selectedV724Align
#print axioms selectedV724Slide
#print axioms selectedV724Family
#print axioms selectedV724Glue
#print axioms selectedV724Coherent
#print axioms selectedV724Object
#print axioms selectedV724Compatible
#print axioms selectedV724Compose
#print axioms selectedV724Eval
#print axioms selectedV724Weight
#print axioms selectedV724Zero
#print axioms selectedV724Frames
#print axioms selectedV724MapWeight
#print axioms selectedV724Include
#print axioms selectedV724Frame
end
end KUOS.Architecture.QiC60SharedEdgeV724
