import KUOS.Architecture.QiC60CoherentZeroBiadjunctionV7_35

/-! Reconstruction from vertex arrows with zero source. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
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
variable (A B : SelectedV688Vertex a b)

theorem selectedV736Cover (s : Site) : ∃ v : Dart, Site.vertex v ≤ s := by
  cases s with
  | vertex v => exact ⟨v, le_rfl⟩
  | edge e => exact ⟨(edgeEndpoints e).1, Or.inl rfl⟩
  | face P =>
    cases P with
    | pentagon w => exact ⟨incidentDart w .s0, incidentDart_endpoint w .s0⟩
    | hexagon t =>
      have h : ∃ o : OrigEdge, o ∈ triangleEdges t := by
        cases t <;> exact ⟨_, List.Mem.head _⟩
      obtain ⟨o, ho⟩ := h
      exact ⟨.first o, ho⟩

variable {X Y : SelectedV721Object A B}

theorem selectedV736Ext (z : selectedV720Zero A B X.family X.glue)
    (f g : X ⟶ Y) (h : ∀ v, f.val (Site.vertex v) = g.val (Site.vertex v)) : f = g := by
  apply Subtype.ext
  funext s
  obtain ⟨v,k⟩ := selectedV736Cover s
  letI := (selectedV720Iso A B X.family X.glue).mp z _ _ k
  apply (cancel_epi (X.glue _ _ k)).mp
  rw [← f.property _ _ k, ← g.property _ _ k, h v]

/-- Extend a single square along a chain using both genuine cocycles. -/
theorem selectedV736Chain (z : selectedV720Zero A B X.family X.glue)
    {i s t : Site} (h : i ≤ s) (k : s ≤ t)
    (l : X.family i ⟶ Y.family i) (f : X.family s ⟶ Y.family s)
    (g : X.family t ⟶ Y.family t)
    (hf : (selectedV706Restrict A B h).map l ≫ Y.glue i s h = X.glue i s h ≫ f)
    (hg : (selectedV706Restrict A B (le_trans h k)).map l ≫ Y.glue i t (le_trans h k) =
      X.glue i t (le_trans h k) ≫ g) :
    (selectedV706Restrict A B k).map f ≫ Y.glue s t k = X.glue s t k ≫ g := by
  letI := (selectedV720Iso A B X.family X.glue).mp z i s h
  apply (cancel_epi ((selectedV706Restrict A B k).map (X.glue i s h))).mp
  have hn : (selectedV706Restrict A B k).map ((selectedV706Restrict A B h).map l) ≫
      (selectedV720Transport A B Y.family h k).hom =
      (selectedV720Transport A B X.family h k).hom ≫
        (selectedV706Restrict A B (le_trans h k)).map l :=
    selectedV727Natural (selectedV706Compose A B h k) l
  rw [← Category.assoc, ← Functor.map_comp, ← hf, Functor.map_comp,
    Category.assoc, Y.coherent i s t h k, ← Category.assoc, hn,
    Category.assoc, hg, ← Category.assoc, ← X.coherent i s t h k, Category.assoc]

def selectedV736Push (z : selectedV720Zero A B X.family X.glue)
    (l : ∀ v, X.family (Site.vertex v) ⟶ Y.family (Site.vertex v))
    (s : Site) (v : Dart) (h : Site.vertex v ≤ s) : X.family s ⟶ Y.family s :=
  letI := (selectedV720Iso A B X.family X.glue).mp z _ _ h
  inv (X.glue _ _ h) ≫ (selectedV706Restrict A B h).map (l v) ≫ Y.glue _ _ h

def selectedV736Match (z : selectedV720Zero A B X.family X.glue)
    (l : ∀ v, X.family (Site.vertex v) ⟶ Y.family (Site.vertex v)) : Prop :=
  ∀ (s : Site) (v w : Dart) (h : Site.vertex v ≤ s) (k : Site.vertex w ≤ s),
    selectedV736Push A B (X := X) (Y := Y) z l s v h =
      selectedV736Push A B (X := X) (Y := Y) z l s w k

theorem selectedV736Recover (z : selectedV720Zero A B X.family X.glue) (f : X ⟶ Y)
    (s : Site) (v : Dart) (h : Site.vertex v ≤ s) :
    selectedV736Push A B (X := X) (Y := Y) z (fun w => f.val (Site.vertex w)) s v h =
      f.val s := by
  letI := (selectedV720Iso A B X.family X.glue).mp z _ _ h
  unfold selectedV736Push
  rw [f.property _ _ h, IsIso.inv_hom_id_assoc]

theorem selectedV736Lift (z : selectedV720Zero A B X.family X.glue)
    (l : ∀ v, X.family (Site.vertex v) ⟶ Y.family (Site.vertex v)) :
    selectedV736Match A B (X := X) (Y := Y) z l ↔
      ∃! f : X ⟶ Y, ∀ v, f.val (Site.vertex v) = l v := by
  constructor
  · intro hm
    choose d hd using selectedV736Cover
    let r (s : Site) := selectedV736Push A B (X := X) (Y := Y) z l s (d s) (hd s)
    have hr (v : Dart) (s : Site) (h : Site.vertex v ≤ s) :
        (selectedV706Restrict A B h).map (l v) ≫ Y.glue _ _ h = X.glue _ _ h ≫ r s := by
      letI := (selectedV720Iso A B X.family X.glue).mp z _ _ h
      unfold r
      rw [hm s (d s) v (hd s) h]
      unfold selectedV736Push
      rw [IsIso.hom_inv_id_assoc]
    have hc : selectedV719Compatible A B X.glue Y.glue r := by
      intro s t k
      exact selectedV736Chain A B (X := X) (Y := Y) z (hd s) k (l (d s)) (r s) (r t)
        (hr _ _ (hd s)) (hr _ _ (le_trans (hd s) k))
    have hv (v : Dart) : r (Site.vertex v) = l v := by
      have w := hr v _ le_rfl
      rw [selectedV720Normalize A B Y.family Y.glue _, selectedV720Normalize A B X.family X.glue _,
        selectedV727Natural (selectedV706Identity A B _) (l v)] at w
      exact ((cancel_epi _).mp w).symm
    exact ⟨⟨r,hc⟩, hv, fun f hf => selectedV736Ext A B z f ⟨r,hc⟩
      (fun v => (hf v).trans (hv v).symm)⟩
  · rintro ⟨f,hf,_⟩
    rw [← funext hf]
    intro s v w h k
    exact (selectedV736Recover A B z f s v h).trans (selectedV736Recover A B z f s w k).symm

def selectedV736Vertices (X Y : SelectedV721Object A B)
    (z : selectedV720Zero A B X.family X.glue) :=
  {l : ∀ v, X.family (Site.vertex v) ⟶ Y.family (Site.vertex v) //
    selectedV736Match A B (X := X) (Y := Y) z l}

def selectedV736Equiv (X Y : SelectedV721Object A B)
    (z : selectedV720Zero A B X.family X.glue) :
    (X ⟶ Y) ≃ selectedV736Vertices A B X Y z where
  toFun f := ⟨fun v => f.val (Site.vertex v), fun s v w h k =>
    (selectedV736Recover A B z f s v h).trans (selectedV736Recover A B z f s w k).symm⟩
  invFun l := Classical.choose ((selectedV736Lift A B (X := X) (Y := Y) z l.val).mp l.property).exists
  left_inv f := by
    apply selectedV736Ext A B z
    exact Classical.choose_spec ((selectedV736Lift A B (X := X) (Y := Y) z
      (fun v => f.val (Site.vertex v))).mp (fun s v w h k =>
        (selectedV736Recover A B z f s v h).trans (selectedV736Recover A B z f s w k).symm)).exists
  right_inv l := by
    apply Subtype.ext
    funext v
    exact Classical.choose_spec
      ((selectedV736Lift A B (X := X) (Y := Y) z l.val).mp l.property).exists v

theorem selectedV736Entrance (D : SelectedV721Object A B) :
    (∃ U, Nonempty ((selectedV722Comparison A B).obj U ⟶ D)) ↔
      ∃ U, Nonempty (selectedV736Vertices A B ((selectedV722Comparison A B).obj U) D
        (selectedV727Zero A B U)) :=
  exists_congr fun U => (selectedV736Equiv A B _ D (selectedV727Zero A B U)).nonempty_congr

theorem selectedV736Reflect (z : selectedV720Zero A B X.family X.glue) (f : X ⟶ Y) :
    IsIso ((selectedV728Reflection A B).map f) ↔ IsIso f := by
  constructor
  · intro h
    letI := (selectedV728Zero A B X).mpr z
    exact (selectedV723Return A B f).mp
      ⟨(selectedV728Adjunction A B).unit.app Y ≫
        (selectedV722Comparison A B).map (inv ((selectedV728Reflection A B).map f)) ≫
          inv ((selectedV728Adjunction A B).unit.app X)⟩
  · intro h
    exact (selectedV728Reflection A B).map_isIso f

theorem selectedV736Faces (z : selectedV720Zero A B X.family X.glue) (f : X ⟶ Y) :
    IsIso f ↔ ∀ P, IsIso (f.val (Site.face P)) :=
  (selectedV736Reflect A B z f).symm.trans (selectedV730Inverted A B f)

theorem selectedV736Zero (D : SelectedV721Object A B) :
    selectedV720Zero A B D.family D.glue ↔
      ∃ U, ∃ f : (selectedV722Comparison A B).obj U ⟶ D,
        IsIso ((selectedV728Reflection A B).map f) := by
  rw [selectedV723Zero A B D]
  constructor
  · rintro ⟨U,⟨f⟩,h⟩
    exact ⟨U,f,(selectedV736Reflect A B (selectedV727Zero A B U) f).mpr
      ((selectedV723Return A B f).mp h)⟩
  · rintro ⟨U,f,h⟩
    exact ⟨U,⟨f⟩,(selectedV723Return A B f).mpr
      ((selectedV736Reflect A B (selectedV727Zero A B U) f).mp h)⟩

theorem selectedV736FaceCriterion (D : SelectedV721Object A B) :
    selectedV720Zero A B D.family D.glue ↔
      ∃ U, ∃ f : (selectedV722Comparison A B).obj U ⟶ D,
        ∀ P, IsIso (f.val (Site.face P)) :=
  (selectedV736Zero A B D).trans (exists_congr fun _ => exists_congr fun f =>
    selectedV730Inverted A B f)

theorem selectedV736Positive (D : SelectedV721Object A B)
    (h : ¬ selectedV720Zero A B D.family D.glue)
    (U : SelectedV688Space selectedV688GlobalH A B)
    (f : (selectedV722Comparison A B).obj U ⟶ D) :
    ∃ (P : Polygon) (q : SelectedV623Over (Site.face P)) (e : Edge),
      0 < selectedV718Weight A B (Site.face P) (f.val (Site.face P)) q e := by
  by_contra hn
  apply h
  apply (selectedV736Zero A B D).mpr
  refine ⟨U,f,(selectedV730Test A B f).mpr ?_⟩
  intro P q e
  exact Nat.eq_zero_of_not_pos (fun hp => hn ⟨P,q,e,hp⟩)

theorem selectedV736Closed :
    ∃ (T : SelectedV688Vertex 0 0) (D : SelectedV721Object T T),
      (∃ U, Nonempty ((selectedV722Comparison T T).obj U ⟶ D)) ∧
      ¬ selectedV720Zero T T D.family D.glue ∧
      ∀ U, ∀ f : (selectedV722Comparison T T).obj U ⟶ D,
        ∃ (P : Polygon) (q : SelectedV623Over (Site.face P)) (e : Edge),
          0 < selectedV718Weight T T (Site.face P) (f.val (Site.face P)) q e := by
  obtain ⟨T,D,h,_,hn⟩ := selectedV723Closed
  have hz := mt (selectedV723Zero T T D).mp hn
  exact ⟨T,D,h,hz,selectedV736Positive T T D hz⟩

#print axioms selectedV736Cover
#print axioms selectedV736Ext
#print axioms selectedV736Chain
#print axioms selectedV736Push
#print axioms selectedV736Match
#print axioms selectedV736Recover
#print axioms selectedV736Lift
#print axioms selectedV736Vertices
#print axioms selectedV736Equiv
#print axioms selectedV736Entrance
#print axioms selectedV736Reflect
#print axioms selectedV736Faces
#print axioms selectedV736Zero
#print axioms selectedV736FaceCriterion
#print axioms selectedV736Positive
#print axioms selectedV736Closed
end
end KUOS.Architecture.QiC60SharedEdgeV736
