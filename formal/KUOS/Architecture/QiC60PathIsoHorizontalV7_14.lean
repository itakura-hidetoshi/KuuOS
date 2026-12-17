import KUOS.Architecture.QiC60PathIsoDescentEquivalenceV7_13

/-! Horizontal composition and comparison for the face-supported total path diagram.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV714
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

def selectedV714Pair {D E F G : Type} [Category.{0} D] [Category.{0} E]
    [Category.{0} F] [Category.{0} G] {L M : D ⥤ E} {R S : F ⥤ G}
    (i : L ≅ M) (j : R ≅ S) :
    selectedV700Pair L R ≅ selectedV700Pair M S :=
  NatIso.ofComponents (fun x =>
    { hom := (i.hom.app x.1, j.hom.app x.2)
      inv := (i.inv.app x.1, j.inv.app x.2)
      hom_inv_id := _root_.Prod.ext (i.app x.1).hom_inv_id (j.app x.2).hom_inv_id
      inv_hom_id := _root_.Prod.ext (i.app x.1).inv_hom_id (j.app x.2).inv_hom_id })
    (by
      intro x y f
      exact _root_.Prod.ext (i.hom.naturality f.1) (j.hom.naturality f.2))

variable (A B C : SelectedV688Vertex a b)

def selectedV714Local (s : Site) :
    (SelectedV712Object A B × SelectedV712Object B C) ⥤
      SelectedV688Space (selectedV700Site s) A C :=
  selectedV700Pair (selectedV712Eval A B s) (selectedV712Eval B C s) ⋙
    selectedV688Compose (selectedV700Site s) A B C

def selectedV714Transition {s t : Site} (h : s ≤ t) :
    selectedV714Local A B C s ⋙ selectedV706Restrict A C h ≅ selectedV714Local A B C t := by
  have e := congrArg (fun F => selectedV700Pair (selectedV712Eval A B s)
    (selectedV712Eval B C s) ⋙ F) (selectedV709Restrict A B C h)
  let i := selectedV714Pair (selectedV712Comparison A B h) (selectedV712Comparison B C h)
  have post {D E F : Type} [Category.{0} D] [Category.{0} E] [Category.{0} F]
      {L M : D ⥤ E} (j : L ≅ M) (J : E ⥤ F) : L ⋙ J ≅ M ⋙ J :=
    NatIso.ofComponents (fun x => J.mapIso (j.app x)) (by
      intro x y f
      exact (J.map_comp (L.map f) (j.hom.app y)).symm.trans
        ((congrArg J.map (j.hom.naturality f)).trans (J.map_comp (j.hom.app x) (M.map f))))
  exact eqToIso e ≪≫ post i (selectedV688Compose (selectedV700Site t) A B C)

def selectedV714Object (x : SelectedV712Object A B × SelectedV712Object B C) :
    SelectedV712Object A C where
  family s := (selectedV714Local A B C s).obj x
  glue _s _t h := (selectedV714Transition A B C h).app x

theorem selectedV714Compatible {x y : SelectedV712Object A B × SelectedV712Object B C}
    (f : x ⟶ y) :
    selectedV711Compatible A C (selectedV714Object A B C x).glue
      (selectedV714Object A B C y).glue (fun s => (selectedV714Local A B C s).map f) := by
  intro s t h
  exact (selectedV714Transition A B C h).hom.naturality f

def selectedV714Compose :
    (SelectedV712Object A B × SelectedV712Object B C) ⥤ SelectedV712Object A C where
  obj := selectedV714Object A B C
  map f := ⟨fun s => (selectedV714Local A B C s).map f, selectedV714Compatible A B C f⟩
  map_id x := by
    apply Subtype.ext
    funext s
    exact (selectedV714Local A B C s).map_id x
  map_comp f g := by
    apply Subtype.ext
    funext s
    exact (selectedV714Local A B C s).map_comp f g

theorem selectedV714Eval (s : Site) :
    selectedV714Compose A B C ⋙ selectedV712Eval A C s = selectedV714Local A B C s := by
  apply CategoryTheory.Functor.hext
  · intro x
    rfl
  · intro x y f
    rfl

def selectedV714FrameIso {X Y : SelectedV712Object A C}
    (i : ∀ s, X.family s ≅ Y.family s) : X ≅ Y := by
  let f : X ⟶ Y := ⟨fun s => (i s).hom, by
    intro s t h
    exact congrArg CategoryTheory.Iso.hom (selectedV710IsoExt t
      ((selectedV706Restrict A C h).mapIso (i s) ≪≫ Y.glue s t h)
      (X.glue s t h ≪≫ i t))⟩
  have hf : IsIso f := (selectedV712Iso A C f).mpr (by
    intro s
    change IsIso (i s).hom
    infer_instance)
  exact asIso f

def selectedV714Lift {D : Type} [Category.{0} D] (F G : D ⥤ SelectedV712Object A C)
    (i : ∀ s, F ⋙ selectedV712Eval A C s ≅ G ⋙ selectedV712Eval A C s) : F ≅ G :=
  NatIso.ofComponents (fun x => selectedV714FrameIso A C
    (X := F.obj x) (Y := G.obj x) (fun s => (i s).app x)) (by
      intro x y f
      apply selectedV712Faithful A C
      intro s
      exact (i s).hom.naturality f)

theorem selectedV714Project (s : Site) :
    selectedV713Comparison A B ⋙ selectedV712Eval A B s = selectedV706Project A B s := by
  apply CategoryTheory.Functor.hext
  · intro x
    rfl
  · intro x y f
    exact heq_of_eq (selectedV713Component A B f s)

def selectedV714Comparison :
    selectedV688Compose selectedV688GlobalH A B C ⋙ selectedV713Comparison A C ≅
      selectedV700Pair (selectedV713Comparison A B) (selectedV713Comparison B C) ⋙
        selectedV714Compose A B C := by
  apply selectedV714Lift A C
  intro s
  have e := congrArg (fun F => selectedV688Compose selectedV688GlobalH A B C ⋙ F)
    (selectedV714Project A C s)
  have k := congrArg₂ selectedV700Pair (selectedV714Project A B s) (selectedV714Project B C s)
  have r := congrArg (fun F => F ⋙ selectedV688Compose (selectedV700Site s) A B C) k
  exact eqToIso (e.trans ((selectedV709Project A B C s).trans r.symm))

theorem selectedV714Iso {x y : SelectedV712Object A B × SelectedV712Object B C}
    (f : x ⟶ y) :
    IsIso ((selectedV714Compose A B C).map f) ↔ ∀ s, IsIso ((selectedV714Local A B C s).map f) :=
  selectedV712Iso A C _

#print axioms selectedV714Pair
#print axioms selectedV714Local
#print axioms selectedV714Transition
#print axioms selectedV714Object
#print axioms selectedV714Compatible
#print axioms selectedV714Compose
#print axioms selectedV714Eval
#print axioms selectedV714FrameIso
#print axioms selectedV714Lift
#print axioms selectedV714Project
#print axioms selectedV714Comparison
#print axioms selectedV714Iso
end
end KUOS.Architecture.QiC60SharedEdgeV714
