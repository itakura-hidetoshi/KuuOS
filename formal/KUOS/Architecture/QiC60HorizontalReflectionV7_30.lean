import KUOS.Architecture.QiC60ReflectionMonadV7_29

/-! Face detection of inverted arrows and horizontal reflection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV730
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
variable (A B : SelectedV688Vertex a b)

theorem selectedV730Inverted {D E : SelectedV721Object A B} (f : D ⟶ E) :
    IsIso ((selectedV728Reflection A B).map f) ↔
      ∀ P, IsIso (f.val (Site.face P)) := by
  let L := selectedV728Reflection A B
  let R := selectedV722Comparison A B
  let u := (selectedV728Adjunction A B).unit
  constructor
  · intro hf P
    let s := Site.face P
    haveI : IsIso (L.map f) := hf
    haveI : IsIso ((u.app D).val s) := selectedV728Face A B D P
    haveI : IsIso ((u.app E).val s) := selectedV728Face A B E P
    haveI : IsIso ((R.map (L.map f)).val s) :=
      (selectedV721Iso A B _).mp (by infer_instance : IsIso (R.map (L.map f))) s
    have h : f.val s ≫ (u.app E).val s =
        (u.app D).val s ≫ (R.map (L.map f)).val s :=
      congrArg (fun k : D ⟶ R.obj (L.obj E) => k.val s) (selectedV728Factor A B f).symm
    exact IsIso.of_isIso_fac_right h
  · intro h
    haveI : IsIso (R.map (L.map f)) := by
      apply (selectedV723Return A B _).mp
      obtain ⟨g,_,_⟩ := selectedV727Lift A B (X := R.obj (L.obj E))
        (Y := R.obj (L.obj D)) (selectedV729Reflected A B D) (fun P => by
          letI := h P
          letI := selectedV728Face A B E P
          exact inv (((selectedV728Adjunction A B).unit.app E).val (Site.face P)) ≫
            inv (f.val (Site.face P)) ≫ (u.app D).val (Site.face P))
      exact ⟨g⟩
    letI : R.Full := (selectedV723Full A B).full
    letI : R.Faithful := (selectedV723Full A B).faithful
    exact isIso_of_reflects_iso (L.map f) R

theorem selectedV730Test {D E : SelectedV721Object A B} (f : D ⟶ E) :
    IsIso ((selectedV728Reflection A B).map f) ↔
      ∀ (P : Polygon) (q : SelectedV623Over (Site.face P)) (e : Edge),
        selectedV718Weight A B (Site.face P) (f.val (Site.face P)) q e = 0 :=
  (selectedV730Inverted A B f).trans (forall_congr' fun P =>
    selectedV718Classification A B (Site.face P) _)

variable (C : SelectedV688Vertex a b)

theorem selectedV730Product {x y : SelectedV721Object A B × SelectedV721Object B C}
    (f : x ⟶ y) :
    IsIso ((selectedV728Reflection A C).map ((selectedV724Compose A B C).map f)) ↔
      IsIso ((selectedV728Reflection A B).map f.1) ∧
      IsIso ((selectedV728Reflection B C).map f.2) := by
  rw [selectedV730Test A C, selectedV730Test A B, selectedV730Test B C]
  constructor
  · intro h
    constructor <;> intro P q e <;>
      have k := (selectedV724MapWeight A B C f (Site.face P) q e).symm.trans (h P q e)
    · omega
    · omega
  · rintro ⟨h,k⟩ P q e
    exact (selectedV724MapWeight A B C f (Site.face P) q e).trans
      (congrArg₂ Nat.add (h P q e) (k P q e))

def selectedV730Pair :
    𝟭 (SelectedV721Object A B × SelectedV721Object B C) ⟶
      selectedV700Pair (selectedV729Monad A B).toFunctor (selectedV729Monad B C).toFunctor where
  app x := ((selectedV728Adjunction A B).unit.app x.1,
    (selectedV728Adjunction B C).unit.app x.2)
  naturality _ _ f := _root_.Prod.ext ((selectedV728Factor A B f.1).symm)
    ((selectedV728Factor B C f.2).symm)

def selectedV730Step :
    selectedV724Compose A B C ⋙ selectedV728Reflection A C ≅
      selectedV700Pair (selectedV729Monad A B).toFunctor (selectedV729Monad B C).toFunctor ⋙
        selectedV724Compose A B C ⋙ selectedV728Reflection A C := by
  let F := selectedV724Compose A B C ⋙ selectedV728Reflection A C
  let t := CategoryTheory.Functor.whiskerRight (selectedV730Pair A B C) F
  have hi (x : SelectedV721Object A B × SelectedV721Object B C) : IsIso (t.app x) := by
    apply (selectedV730Product A B C ((selectedV730Pair A B C).app x)).mpr
    exact ⟨(selectedV730Inverted A B _).mpr (selectedV728Face A B x.1),
      (selectedV730Inverted B C _).mpr (selectedV728Face B C x.2)⟩
  letI : ∀ x, IsIso (t.app x) := hi
  letI : IsIso t := NatIso.isIso_of_isIso_app t
  exact (CategoryTheory.Functor.leftUnitor F).symm ≪≫ asIso t

def selectedV730Comparison :
    selectedV688Compose selectedV688GlobalH A B C ⋙ selectedV722Comparison A C ≅
      selectedV700Pair (selectedV722Comparison A B) (selectedV722Comparison B C) ⋙
        selectedV724Compose A B C :=
  CategoryTheory.Functor.isoWhiskerRight (selectedV714Comparison A B C)
    (selectedV721Include A C) ≪≫
  CategoryTheory.Functor.isoWhiskerLeft
    (selectedV700Pair (selectedV713Comparison A B) (selectedV713Comparison B C))
    (selectedV724Include A B C)

def selectedV730Horizontal :
    selectedV724Compose A B C ⋙ selectedV728Reflection A C ≅
      selectedV700Pair (selectedV728Reflection A B) (selectedV728Reflection B C) ⋙
        selectedV688Compose selectedV688GlobalH A B C :=
  selectedV730Step A B C ≪≫
    CategoryTheory.Functor.isoWhiskerLeft
      (selectedV700Pair (selectedV728Reflection A B) (selectedV728Reflection B C))
      (CategoryTheory.Functor.isoWhiskerRight (selectedV730Comparison A B C).symm
        (selectedV728Reflection A C) ≪≫
       CategoryTheory.Functor.isoWhiskerLeft (selectedV688Compose selectedV688GlobalH A B C)
        (selectedV728Retract A C))

def selectedV730Unit :
    (selectedV728Reflection A A).obj (selectedV725Unit A) ≅
      selectedV688Unit selectedV688GlobalH A :=
  (selectedV728Retract A A).app (selectedV688Unit selectedV688GlobalH A)

theorem selectedV730Natural {x y : SelectedV721Object A B × SelectedV721Object B C}
    (f : x ⟶ y) :
    (selectedV728Reflection A C).map ((selectedV724Compose A B C).map f) ≫
      ((selectedV730Horizontal A B C).app y).hom =
    ((selectedV730Horizontal A B C).app x).hom ≫
      (selectedV688Compose selectedV688GlobalH A B C).map
        ((selectedV700Pair (selectedV728Reflection A B) (selectedV728Reflection B C)).map f) :=
  (selectedV730Horizontal A B C).hom.naturality f

theorem selectedV730Unique (x : SelectedV721Object A B × SelectedV721Object B C)
    (i : (selectedV728Reflection A C).obj ((selectedV724Compose A B C).obj x) ≅
      (selectedV688Compose selectedV688GlobalH A B C).obj
        ((selectedV728Reflection A B).obj x.1, (selectedV728Reflection B C).obj x.2)) :
    i = (selectedV730Horizontal A B C).app x :=
  selectedV717Thin A C _ _

#print axioms selectedV730Inverted
#print axioms selectedV730Test
#print axioms selectedV730Product
#print axioms selectedV730Pair
#print axioms selectedV730Step
#print axioms selectedV730Comparison
#print axioms selectedV730Horizontal
#print axioms selectedV730Unit
#print axioms selectedV730Natural
#print axioms selectedV730Unique
end
end KUOS.Architecture.QiC60SharedEdgeV730
