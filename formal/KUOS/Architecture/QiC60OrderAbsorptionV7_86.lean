import KUOS.Architecture.QiC60AdjointTripleV7_85

/-! Absorption, order comparison and preservation of incidence weights.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV786
open KUOS.Architecture.QiC60SharedEdgeV785
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV784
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

def selectedV786Comonad : CategoryTheory.Comonad (SelectedV721Object A B) :=
  (selectedV784Adj A B).toComonad

theorem selectedV786Delta : IsIso (selectedV786Comonad A B).δ := by
  letI := selectedV785Unit A B
  change IsIso (CategoryTheory.Functor.whiskerRight
    (CategoryTheory.Functor.whiskerLeft (selectedV784Right A B)
      (selectedV784Adj A B).unit) (selectedV722Comparison A B))
  infer_instance


def selectedV786TT : (selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B) ≅ (selectedV728Reflection A B ⋙ selectedV722Comparison A B) :=
  selectedV729Idempotent A B

def selectedV786CC : (selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B) ≅ (selectedV784Right A B ⋙ selectedV722Comparison A B) := by
  letI := selectedV786Delta A B
  exact (asIso (selectedV786Comonad A B).δ).symm

/-- First C, then T. -/
def selectedV786TC : (selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B) ≅ (selectedV784Right A B ⋙ selectedV722Comparison A B) :=
  CategoryTheory.Functor.isoWhiskerRight (CategoryTheory.Functor.isoWhiskerLeft (selectedV784Right A B)
    (selectedV728Retract A B)) (selectedV722Comparison A B)

/-- First T, then C. -/
def selectedV786CT : (selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B) ≅ (selectedV728Reflection A B ⋙ selectedV722Comparison A B) :=
  CategoryTheory.Functor.isoWhiskerRight (CategoryTheory.Functor.isoWhiskerLeft (selectedV728Reflection A B)
    (selectedV785Coretract A B).symm) (selectedV722Comparison A B)

def selectedV786Bridge : (selectedV784Right A B ⋙ selectedV722Comparison A B) ⟶ (selectedV728Reflection A B ⋙ selectedV722Comparison A B) :=
  CategoryTheory.Functor.whiskerRight (selectedV785Compare A B) (selectedV722Comparison A B)

def selectedV786Order : ((selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B)) ⟶ ((selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B)) :=
  (selectedV786TC A B).hom ≫ selectedV786Bridge A B ≫ (selectedV786CT A B).inv

variable (D : SelectedV721Object A B)

theorem selectedV786Image :
    (selectedV786Bridge A B).app D =
      (selectedV784Adj A B).counit.app D ≫ (selectedV728Adjunction A B).unit.app D :=
  selectedV785Image A B D

theorem selectedV786Recover :
    (selectedV786TC A B).inv.app D ≫ (selectedV786Order A B).app D ≫
      (selectedV786CT A B).hom.app D = (selectedV786Bridge A B).app D := by
  change ((selectedV786TC A B).app D).inv ≫
    (((selectedV786TC A B).app D).hom ≫ (selectedV786Bridge A B).app D ≫
      ((selectedV786CT A B).app D).inv) ≫ ((selectedV786CT A B).app D).hom = _
  rw [Category.assoc,Category.assoc,Iso.inv_hom_id,Category.comp_id,← Category.assoc,Iso.inv_hom_id,Category.id_comp]

theorem selectedV786Reverse :
    Nonempty (((selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B)).obj D ⟶ ((selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B)).obj D) ↔
      selectedV720Zero A B D.family D.glue := by
  rw [← selectedV785Reverse A B D]
  constructor
  · rintro ⟨f⟩
    exact ⟨(selectedV723Full A B).preimage
      ((selectedV786CT A B).inv.app D ≫ f ≫ (selectedV786TC A B).hom.app D)⟩
  · rintro ⟨f⟩
    exact ⟨(selectedV786CT A B).hom.app D ≫ (selectedV722Comparison A B).map f ≫
      (selectedV786TC A B).inv.app D⟩

theorem selectedV786Iso :
    IsIso ((selectedV786Order A B).app D) ↔ selectedV720Zero A B D.family D.glue :=
  (selectedV723Return A B ((selectedV786Order A B).app D)).symm.trans
    (selectedV786Reverse A B D)

theorem selectedV786Commute :
    Nonempty (((selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B)).obj D ≅ ((selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B)).obj D) ↔
      selectedV720Zero A B D.family D.glue := by
  constructor
  · rintro ⟨i⟩
    exact (selectedV786Reverse A B D).mp ⟨i.inv⟩
  · intro z
    letI := (selectedV786Iso A B D).mpr z
    exact ⟨asIso ((selectedV786Order A B).app D)⟩

theorem selectedV786Obstruction :
    IsEmpty (((selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B)).obj D ⟶ ((selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B)).obj D) ↔
      ∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
        0 < selectedV720Weight A B D.family D.glue h q e := by
  rw [← selectedV785Obstruction A B D,← not_nonempty_iff,← not_nonempty_iff,
    selectedV786Reverse,selectedV785Reverse]

theorem selectedV786Natural :
    Nonempty (((selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B)) ≅ ((selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B))) ↔
      ∀ Y : SelectedV721Object A B, selectedV720Zero A B Y.family Y.glue := by
  constructor
  · rintro ⟨i⟩ Y
    exact (selectedV786Commute A B Y).mp ⟨i.app Y⟩
  · intro z
    letI : ∀ Y, IsIso ((selectedV786Order A B).app Y) :=
      fun Y => (selectedV786Iso A B Y).mpr (z Y)
    letI := NatIso.isIso_of_isIso_app (selectedV786Order A B)
    exact ⟨asIso (selectedV786Order A B)⟩

theorem selectedV786Direction (w : Nonempty (SelectedV685Global A.steps B.steps)) :
    Nonempty (((selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B)) ⟶ ((selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B))) ∧
      IsEmpty (((selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B)) ⟶ ((selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B))) := by
  obtain ⟨X⟩ := w
  obtain ⟨p⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  let Y := selectedV722Section A B X p
  refine ⟨⟨selectedV786Order A B⟩,⟨fun α => ?_⟩⟩
  have z := (selectedV786Reverse A B Y).mp ⟨α.app Y⟩
  exact (selectedV785NoReturn A B X p).false (Classical.choice ((selectedV785Reverse A B Y).mpr z))

theorem selectedV786Transport {X Y U V : SelectedV721Object A B}
    (i : X ≅ Y) (f : Y ⟶ U) (j : U ≅ V) (s : Site) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s ((i.hom ≫ f ≫ j.hom).val s) q e =
      selectedV718Weight A B s (f.val s) q e := by
  have hi : IsIso (i.hom.val s) := (selectedV721Iso A B i.hom).mp (by infer_instance) s
  have hj : IsIso (j.hom.val s) := (selectedV721Iso A B j.hom).mp (by infer_instance) s
  change selectedV718Weight A B s (i.hom.val s ≫ f.val s ≫ j.hom.val s) q e = _
  rw [selectedV718Vertical,selectedV718Vertical,
    (selectedV718Classification A B s (i.hom.val s)).mp hi q e,
    (selectedV718Classification A B s (j.hom.val s)).mp hj q e,Nat.zero_add,Nat.add_zero]

theorem selectedV786Weight (s : Site) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s (((selectedV786Order A B).app D).val s) q e =
      selectedV709Weight A B ((selectedV785Compare A B).app D) q.val e := by
  refine (selectedV786Transport A B ((selectedV786TC A B).app D)
    ((selectedV786Bridge A B).app D) ((selectedV786CT A B).app D).symm s q e).trans ?_
  let f := (selectedV785Compare A B).app D
  change selectedV718Weight A B s ((selectedV713Hom A B _ _ f).val s) q e = _
  rw [selectedV713Component,selectedV718Project]

theorem selectedV786Parallel (f : ((selectedV784Right A B ⋙ selectedV722Comparison A B) ⋙ (selectedV728Reflection A B ⋙ selectedV722Comparison A B)).obj D ⟶ ((selectedV728Reflection A B ⋙ selectedV722Comparison A B) ⋙ (selectedV784Right A B ⋙ selectedV722Comparison A B)).obj D)
    (s : Site) (q : SelectedV623Over s) (e : Edge) :
    selectedV718Weight A B s (f.val s) q e =
      selectedV709Weight A B ((selectedV785Compare A B).app D) q.val e :=
  (selectedV719Parallel A B s (f.val s) (((selectedV786Order A B).app D).val s) q e).trans
    (selectedV786Weight A B D s q e)

theorem selectedV786Budget {s t : Site} (h : s ≤ t) (q : SelectedV623Over t) (e : Edge) :
    selectedV718Weight A B t (((selectedV786Order A B).app D).val t) q e =
      selectedV718Weight A B s (((selectedV784Adj A B).counit.app D).val s)
        (selectedV623Include h q) e +
      selectedV720Weight A B D.family D.glue h q e +
      selectedV718Weight A B t (((selectedV728Adjunction A B).unit.app D).val t) q e :=
  (selectedV786Weight A B D t q e).trans (selectedV785Budget A B D h q e)

theorem selectedV786Detect :
    IsIso ((selectedV786Order A B).app D) ↔
      ∀ p : SelectedV623Flag, ∀ e : Edge,
        selectedV718Weight A B (Site.face (selectedV623Face p))
          (((selectedV786Order A B).app D).val (Site.face (selectedV623Face p)))
          ⟨p,le_rfl⟩ e = 0 := by
  rw [selectedV786Iso,← selectedV785Iso A B D,selectedV709Classification]
  exact forall_congr' fun p => forall_congr' fun e =>
    (congrArg (fun n : Nat => n = 0)
      (selectedV786Weight A B D (Site.face (selectedV623Face p)) ⟨p,le_rfl⟩ e)).symm.to_iff

theorem selectedV786One (X : SelectedV685Global A.steps B.steps)
    (p : SelectedV623Flag) (e : Edge) :
    selectedV718Weight A B (Site.face (selectedV623Face p))
      (((selectedV786Order A B).app (selectedV722Section A B X p)).val
        (Site.face (selectedV623Face p))) ⟨p,le_rfl⟩ e = 1 :=
  (selectedV786Weight A B (selectedV722Section A B X p) (Site.face (selectedV623Face p)) ⟨p,le_rfl⟩ e).trans
    (selectedV785One A B X p e)

theorem selectedV786Closed :
    ∃ (U : SelectedV688Vertex 0 0) (Y : SelectedV721Object U U) (p : SelectedV623Flag),
      (∀ e : Edge, selectedV718Weight U U (Site.face (selectedV623Face p))
        (((selectedV786Order U U).app Y).val (Site.face (selectedV623Face p))) ⟨p,le_rfl⟩ e = 1) ∧
      IsEmpty (((selectedV729Monad U U).toFunctor ⋙ (selectedV786Comonad U U).toFunctor).obj Y ⟶
        ((selectedV786Comonad U U).toFunctor ⋙ (selectedV729Monad U U).toFunctor).obj Y) := by
  obtain ⟨U,_,Y,p,hp⟩ := selectedV785Closed
  refine ⟨U,Y,p,fun e => (selectedV786Weight U U Y (Site.face (selectedV623Face p)) ⟨p,le_rfl⟩ e).trans (hp e),?_⟩
  refine ⟨fun f => ?_⟩
  have z := (selectedV786Reverse U U Y).mp ⟨f⟩
  have zero := (selectedV709Classification U U _).mp ((selectedV785Iso U U Y).mpr z) p p.1
  exact Nat.zero_ne_one (zero.symm.trans (hp p.1))

#print axioms selectedV786Comonad
#print axioms selectedV786Delta
#print axioms selectedV786TT
#print axioms selectedV786CC
#print axioms selectedV786TC
#print axioms selectedV786CT
#print axioms selectedV786Bridge
#print axioms selectedV786Order
#print axioms selectedV786Image
#print axioms selectedV786Recover
#print axioms selectedV786Reverse
#print axioms selectedV786Iso
#print axioms selectedV786Commute
#print axioms selectedV786Obstruction
#print axioms selectedV786Natural
#print axioms selectedV786Direction
#print axioms selectedV786Transport
#print axioms selectedV786Weight
#print axioms selectedV786Parallel
#print axioms selectedV786Budget
#print axioms selectedV786Detect
#print axioms selectedV786One
#print axioms selectedV786Closed
end
end KUOS.Architecture.QiC60SharedEdgeV786
