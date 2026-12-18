import KUOS.Architecture.QiC60UniversalExitV7_27
import Mathlib.CategoryTheory.Adjunction.FullyFaithful

/-! Reflection of coherent descent and exact unit weights.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV728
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

def selectedV728Obj (D : SelectedV721Object A B) :=
  (selectedV727Universal A B D).choose

def selectedV728Arrow (D : SelectedV721Object A B) :
    D ⟶ (selectedV722Comparison A B).obj (selectedV728Obj A B D) :=
  (selectedV727Universal A B D).choose_spec.choose

def selectedV728Equiv (D : SelectedV721Object A B)
    (U : SelectedV688Space selectedV688GlobalH A B) :
    (selectedV728Obj A B D ⟶ U) ≃ (D ⟶ (selectedV722Comparison A B).obj U) := by
  let h := (selectedV727Universal A B D).choose_spec.choose_spec U
  exact Equiv.ofBijective (fun f => selectedV728Arrow A B D ≫ (selectedV722Comparison A B).map f)
    ⟨fun f g e => (h (selectedV728Arrow A B D ≫ (selectedV722Comparison A B).map g)).unique e rfl, fun l => (h l).exists⟩

theorem selectedV728Natural (D : SelectedV721Object A B)
    (U V : SelectedV688Space selectedV688GlobalH A B)
    (g : U ⟶ V) (f : selectedV728Obj A B D ⟶ U) :
    selectedV728Equiv A B D V (f ≫ g) =
      selectedV728Equiv A B D U f ≫ (selectedV722Comparison A B).map g := by
  change selectedV728Arrow A B D ≫ (selectedV722Comparison A B).map (f ≫ g) =
    (selectedV728Arrow A B D ≫ (selectedV722Comparison A B).map f) ≫ _
  rw [Functor.map_comp, Category.assoc]

def selectedV728Reflection :
    SelectedV721Object A B ⥤ SelectedV688Space selectedV688GlobalH A B :=
  Adjunction.leftAdjointOfEquiv (G := selectedV722Comparison A B)
    (F_obj := selectedV728Obj A B) (selectedV728Equiv A B) (selectedV728Natural A B)

def selectedV728Adjunction :
    selectedV728Reflection A B ⊣ selectedV722Comparison A B :=
  Adjunction.adjunctionOfEquivLeft (G := selectedV722Comparison A B)
    (F_obj := selectedV728Obj A B) (selectedV728Equiv A B) (selectedV728Natural A B)

theorem selectedV728Factor {D E : SelectedV721Object A B} (f : D ⟶ E) :
    (selectedV728Adjunction A B).unit.app D ≫
      (selectedV722Comparison A B).map ((selectedV728Reflection A B).map f) =
      f ≫ (selectedV728Adjunction A B).unit.app E :=
  ((selectedV728Adjunction A B).unit.naturality f).symm

theorem selectedV728Triangles (D : SelectedV721Object A B)
    (U : SelectedV688Space selectedV688GlobalH A B) :
    (selectedV728Reflection A B).map ((selectedV728Adjunction A B).unit.app D) ≫
      (selectedV728Adjunction A B).counit.app ((selectedV728Reflection A B).obj D) = 𝟙 _ ∧
    (selectedV728Adjunction A B).unit.app ((selectedV722Comparison A B).obj U) ≫
      (selectedV722Comparison A B).map ((selectedV728Adjunction A B).counit.app U) = 𝟙 _ :=
  ⟨(selectedV728Adjunction A B).left_triangle_components D,
   (selectedV728Adjunction A B).right_triangle_components U⟩

theorem selectedV728Counit : IsIso (selectedV728Adjunction A B).counit := by
  letI := (selectedV723Full A B).full
  letI := (selectedV723Full A B).faithful
  infer_instance

def selectedV728Retract :
    selectedV722Comparison A B ⋙ selectedV728Reflection A B ≅ 𝟭 _ := by
  letI := selectedV728Counit A B
  exact asIso (selectedV728Adjunction A B).counit

theorem selectedV728Image (D : SelectedV721Object A B) :
    IsIso ((selectedV728Adjunction A B).unit.app D) ↔
      (selectedV722Comparison A B).essImage D := by
  letI := (selectedV723Full A B).full
  letI := (selectedV723Full A B).faithful
  exact (selectedV728Adjunction A B).isIso_unit_app_iff_mem_essImage

theorem selectedV728Zero (D : SelectedV721Object A B) :
    IsIso ((selectedV728Adjunction A B).unit.app D) ↔
      selectedV720Zero A B D.family D.glue := by
  rw [selectedV728Image, selectedV723Zero]
  constructor
  · rintro ⟨U,⟨i⟩⟩
    exact ⟨U,⟨i.hom⟩,⟨i.inv⟩⟩
  · rintro ⟨U,⟨f⟩,h⟩
    letI := (selectedV723Return A B f).mp h
    exact ⟨U,⟨asIso f⟩⟩

theorem selectedV728Face (D : SelectedV721Object A B) (P : Polygon) :
    IsIso (((selectedV728Adjunction A B).unit.app D).val (Site.face P)) := by
  obtain ⟨U,r,hr,h⟩ := selectedV727Exit A B D
  obtain ⟨g,hg,_⟩ := h _ (selectedV727Zero A B _) ((selectedV728Adjunction A B).unit.app D)
  have ig := (selectedV723Return A B g).mp
    ⟨(selectedV722Comparison A B).map (((selectedV728Adjunction A B).homEquiv D U).symm r)⟩
  rw [← hg]
  change IsIso (r.val (Site.face P) ≫ g.val (Site.face P))
  letI := hr P
  letI : IsIso (g.val (Site.face P)) := (selectedV721Iso A B g).mp ig (Site.face P)
  infer_instance

theorem selectedV728Weight (D : SelectedV721Object A B) (s : Site)
    (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s (((selectedV728Adjunction A B).unit.app D).val s) q e =
      selectedV720Weight A B D.family D.glue
        (show s ≤ Site.face (selectedV623Face q.val) from q.property) ⟨q.val, le_rfl⟩ e := by
  let P := selectedV623Face q.val
  let t : SelectedV623Over (Site.face P) := ⟨q.val, le_rfl⟩
  exact (selectedV723Reverse A B ((selectedV728Adjunction A B).unit.app D)
    q.property t e).trans (congrArg (fun n => selectedV720Weight A B D.family D.glue
      q.property t e + n) ((selectedV718Classification A B (Site.face P) _).mp
        (selectedV728Face A B D P) t e))

theorem selectedV728Closed :
    ∃ (T : SelectedV688Vertex 0 0) (D : SelectedV721Object T T),
      (∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
        selectedV720Weight T T D.family D.glue h q e = 1) ∧
      (∀ P, IsIso (((selectedV728Adjunction T T).unit.app D).val (Site.face P))) ∧
      ¬ IsIso ((selectedV728Adjunction T T).unit.app D) := by
  obtain ⟨T,_,D,pos,_,_⟩ := selectedV722Closed
  refine ⟨T,D,pos,selectedV728Face T T D,?_⟩
  intro hi
  obtain ⟨s,t,h,q,e,hq⟩ := pos
  exact Nat.zero_ne_one (((selectedV728Zero T T D).mp hi s t h q e).symm.trans hq)

#print axioms selectedV728Obj
#print axioms selectedV728Arrow
#print axioms selectedV728Equiv
#print axioms selectedV728Natural
#print axioms selectedV728Reflection
#print axioms selectedV728Adjunction
#print axioms selectedV728Factor
#print axioms selectedV728Triangles
#print axioms selectedV728Counit
#print axioms selectedV728Retract
#print axioms selectedV728Image
#print axioms selectedV728Zero
#print axioms selectedV728Face
#print axioms selectedV728Weight
#print axioms selectedV728Closed
end
end KUOS.Architecture.QiC60SharedEdgeV728
