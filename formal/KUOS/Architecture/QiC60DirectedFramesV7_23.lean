import KUOS.Architecture.QiC60PositiveDescentV7_22

/-! Mutual frames, directed transport and exact factorization weights.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV723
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

def selectedV723Full : (selectedV722Comparison A B).FullyFaithful :=
  (selectedV713FullyFaithful A B).comp (selectedV721FullyFaithful A B)

variable {D E : SelectedV721Object A B}
  {U V : SelectedV688Space selectedV688GlobalH A B}

theorem selectedV723End (f : D ⟶ D) : f = 𝟙 D := by
  apply selectedV721Faithful A B
  intro s
  exact selectedV720Rigid A B s (f.val s) (Iso.refl _)

def selectedV723Mutual (f : D ⟶ E) (g : E ⟶ D) : D ≅ E where
  hom := f
  inv := g
  hom_inv_id := selectedV723End A B _
  inv_hom_id := selectedV723End A B _

theorem selectedV723Return (f : D ⟶ E) :
    Nonempty (E ⟶ D) ↔ IsIso f := by
  constructor
  · rintro ⟨g⟩
    exact ⟨⟨g, selectedV723End A B _, selectedV723End A B _⟩⟩
  · intro h
    exact ⟨inv f⟩

theorem selectedV723Pointwise (D : SelectedV721Object A B)
    (U : SelectedV688Space selectedV688GlobalH A B) :
    Nonempty (selectedV710Frame A B D.family U) ↔
      ∀ s, Nonempty ((selectedV706Project A B s).obj U ⟶ D.family s) ∧
        Nonempty (D.family s ⟶ (selectedV706Project A B s).obj U) := by
  constructor
  · rintro ⟨i⟩ s
    exact ⟨⟨(i s).hom⟩, ⟨(i s).inv⟩⟩
  · intro h
    refine ⟨fun s => ?_⟩
    let f := Classical.choice (h s).1
    let g := Classical.choice (h s).2
    exact ⟨f, g, selectedV720Rigid A B s (f ≫ g) (Iso.refl _),
      selectedV720Rigid A B s (g ≫ f) (Iso.refl _)⟩

theorem selectedV723Fixed (D : SelectedV721Object A B)
    (U : SelectedV688Space selectedV688GlobalH A B) :
    (Nonempty ((selectedV722Comparison A B).obj U ⟶ D) ∧
      Nonempty (D ⟶ (selectedV722Comparison A B).obj U)) ↔
      Nonempty (selectedV710Frame A B D.family U) := by
  constructor
  · rintro ⟨⟨r⟩, ⟨l⟩⟩
    exact (selectedV723Pointwise A B D U).mpr (fun s => ⟨⟨r.val s⟩, ⟨l.val s⟩⟩)
  · rintro ⟨i⟩
    let f : (selectedV722Comparison A B).obj U ⟶ D :=
      ⟨fun s => (i s).hom, fun _ _ h => selectedV720Realizes A B D.family D.glue U i h⟩
    refine ⟨⟨f⟩, (selectedV723Return A B f).mpr ((selectedV721Iso A B f).mpr ?_)⟩
    intro s
    change IsIso (i s).hom
    infer_instance

theorem selectedV723Zero (D : SelectedV721Object A B) :
    selectedV720Zero A B D.family D.glue ↔
    ∃ U, Nonempty ((selectedV722Comparison A B).obj U ⟶ D) ∧
      Nonempty (D ⟶ (selectedV722Comparison A B).obj U) :=
  (selectedV720Frame A B D.family D.glue).trans
    (exists_congr fun U => (selectedV723Fixed A B D U).symm)

section Transport
variable (r : (selectedV722Comparison A B).obj U ⟶ D)
    (l : D ⟶ (selectedV722Comparison A B).obj V)
    {s t : Site} (h : s ≤ t) (q : SelectedV623Over t) (e : Edge)

theorem selectedV723Reverse :
    selectedV718Weight A B s (l.val s) (selectedV623Include h q) e =
      selectedV720Weight A B D.family D.glue h q e + selectedV718Weight A B t (l.val t) q e :=
  selectedV719Right A B h (l.val s) (l.val t) (D.glue s t h)
    ((selectedV713Object A B V).glue s t h).hom q e (by infer_instance)

theorem selectedV723ForwardOrder :
    selectedV718Weight A B s (r.val s) (selectedV623Include h q) e ≤
      selectedV718Weight A B t (r.val t) q e ∧
    (selectedV718Weight A B s (r.val s) (selectedV623Include h q) e <
      selectedV718Weight A B t (r.val t) q e ↔ 0 < selectedV720Weight A B D.family D.glue h q e) := by
  rw [selectedV722Transfer A B U D r h q e]
  omega

theorem selectedV723ReverseOrder :
    selectedV718Weight A B t (l.val t) q e ≤
      selectedV718Weight A B s (l.val s) (selectedV623Include h q) e ∧
    (selectedV718Weight A B t (l.val t) q e <
      selectedV718Weight A B s (l.val s) (selectedV623Include h q) e ↔
        0 < selectedV720Weight A B D.family D.glue h q e) := by
  rw [selectedV723Reverse A B l h q e]
  omega

theorem selectedV723Pre (f : V ⟶ U) :
    selectedV718Weight A B t (((selectedV722Comparison A B).map f ≫ r).val t) q e =
      selectedV709Weight A B f q.val e + selectedV718Weight A B t (r.val t) q e := by
  change selectedV718Weight A B t ((selectedV713Hom A B V U f).val t ≫ r.val t) q e = _
  rw [selectedV718Vertical, selectedV713Component, selectedV718Project]

theorem selectedV723Post (g : D ⟶ E) :
    selectedV718Weight A B t ((r ≫ g).val t) q e =
      selectedV718Weight A B t (r.val t) q e + selectedV718Weight A B t (g.val t) q e :=
  selectedV718Vertical A B t (r.val t) (g.val t) q e

theorem selectedV723Factor :
    ∃! f : U ⟶ V, (selectedV722Comparison A B).map f = r ≫ l := by
  let F := selectedV723Full A B
  refine ⟨F.preimage (r ≫ l), F.map_preimage _, ?_⟩
  intro f hf
  exact (F.preimage_map f).symm.trans (congrArg F.preimage hf)

/-- Every parallel global arrow has the same budget. Only the unique
preimage of the composite is asserted to give the actual factorization. -/
theorem selectedV723Budget (f : U ⟶ V) :
    selectedV709Weight A B f q.val e =
      selectedV718Weight A B s (r.val s) (selectedV623Include h q) e +
      selectedV720Weight A B D.family D.glue h q e +
      selectedV718Weight A B t (l.val t) q e := by
  rw [← selectedV718Project A B t f q e,
    selectedV719Parallel A B t ((selectedV706Project A B t).map f) (r.val t ≫ l.val t) q e,
    selectedV718Vertical, selectedV722Transfer A B U D r h q e]

theorem selectedV723Sharp (f : U ⟶ V) :
    selectedV720Weight A B D.family D.glue h q e ≤ selectedV709Weight A B f q.val e ∧
    (selectedV720Weight A B D.family D.glue h q e = selectedV709Weight A B f q.val e ↔
      selectedV718Weight A B s (r.val s) (selectedV623Include h q) e = 0 ∧
      selectedV718Weight A B t (l.val t) q e = 0) := by
  rw [selectedV723Budget A B r l h q e f]
  omega
end Transport

variable (X : SelectedV685Global A.steps B.steps) (p : SelectedV623Flag)

def selectedV723Exit :
    selectedV722Section A B X p ⟶ (selectedV722Comparison A B).obj
      ((selectedV688GlobalSingle A B).obj (selectedV722Level A B X true)) :=
  ⟨fun s => (selectedV722At A B s).map (selectedV722Arrow A B X
      (selectedV722Stage p s) true (fun _ => rfl)), by
    intro s t h
    exact (Category.comp_id _).trans (selectedV722Chain A B X t _ _ true
      (selectedV722Mono p h) (fun _ => rfl)).symm⟩

theorem selectedV723Move :
    selectedV722Frame A B X p ≫ selectedV723Exit A B X p =
    (selectedV722Comparison A B).map ((selectedV688GlobalSingle A B).map
      (selectedV722Arrow A B X false true (fun _ => rfl))) := by
  apply selectedV721Faithful A B
  intro s
  exact (selectedV722Chain A B X s false (selectedV722Stage p s) true
    (fun z => False.elim (Bool.false_ne_true z)) (fun _ => rfl)).trans
    (selectedV713Component A B ((selectedV688GlobalSingle A B).map
      (selectedV722Arrow A B X false true (fun _ => rfl))) s).symm

theorem selectedV723Closed :
    ∃ (T : SelectedV688Vertex 0 0) (D : SelectedV721Object T T),
      (∃ U, Nonempty ((selectedV722Comparison T T).obj U ⟶ D)) ∧
      (∃ V, Nonempty (D ⟶ (selectedV722Comparison T T).obj V)) ∧
      ¬ ∃ W, Nonempty ((selectedV722Comparison T T).obj W ⟶ D) ∧
        Nonempty (D ⟶ (selectedV722Comparison T T).obj W) := by
  let T := selectedV722Vertex 0
  let Y := selectedV685SelfGlobal T.steps
  obtain ⟨q⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  obtain ⟨r, hn⟩ := selectedV722Separation T T Y q
  refine ⟨T, selectedV722Section T T Y q, r, ⟨_, ⟨selectedV723Exit T T Y q⟩⟩, ?_⟩
  rintro ⟨W, hw⟩
  exact (hn W).false (Classical.choice ((selectedV723Fixed T T _ W).mp hw))

#print axioms selectedV723Full
#print axioms selectedV723End
#print axioms selectedV723Mutual
#print axioms selectedV723Return
#print axioms selectedV723Pointwise
#print axioms selectedV723Fixed
#print axioms selectedV723Zero
#print axioms selectedV723Reverse
#print axioms selectedV723ForwardOrder
#print axioms selectedV723ReverseOrder
#print axioms selectedV723Pre
#print axioms selectedV723Post
#print axioms selectedV723Factor
#print axioms selectedV723Budget
#print axioms selectedV723Sharp
#print axioms selectedV723Exit
#print axioms selectedV723Move
#print axioms selectedV723Closed
end
end KUOS.Architecture.QiC60SharedEdgeV723
