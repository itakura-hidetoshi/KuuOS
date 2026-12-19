import KUOS.Architecture.QiC60VertexEntranceV7_36

/-! Edge tests and sharp numerical entrance budgets. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV737
open KUOS.Architecture.QiC60SharedEdgeV736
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


theorem selectedV737Cover :
    ∀ (p : Polygon) (v : Dart), dartOnFace v p →
      ∃ i : Fin 6, i.val < polygonSideCount p ∧ cyclicBoundaryDart p i.val = v := by
  suffices h : ∀ (p : Polygon) (v : Dart),
      (match p with
       | .pentagon u => decide (v.endpoint = u)
       | .hexagon t => decide (v.edge ∈ triangleEdges t)) = true →
      ∃ i : Fin 6, i.val < polygonSideCount p ∧ cyclicBoundaryDart p i.val = v by
    intro p v hv
    apply h
    cases p <;> simp only [decide_eq_true_eq] <;> exact hv
  decide

theorem selectedV737Connected {α : Sort*} (p : Polygon)
    (F : ∀ v : Dart, Site.vertex v ≤ Site.face p → α)
    (step : ∀ (e : Edge) (k : Site.edge e ≤ Site.face p) (v w : Dart)
      (h : Site.vertex v ≤ Site.edge e) (j : Site.vertex w ≤ Site.edge e),
      F v (le_trans h k) = F w (le_trans j k))
    (v w : Dart) (hv : Site.vertex v ≤ Site.face p) (hw : Site.vertex w ≤ Site.face p) :
    F v hv = F w hw := by
  have bound : polygonSideCount p ≤ 6 := by cases p <;> simp [polygonSideCount]
  have h0 : Site.vertex (cyclicBoundaryDart p 0) ≤ Site.face p :=
    cyclicBoundaryDart_onFace p ⟨0, by decide⟩ (Nat.zero_le _)
  have walk (n : Nat) (hn : n ≤ polygonSideCount p)
      (h : Site.vertex (cyclicBoundaryDart p n) ≤ Site.face p) :
      F (cyclicBoundaryDart p n) h = F (cyclicBoundaryDart p 0) h0 := by
    induction n with
    | zero => rfl
    | succ n ih =>
      obtain ⟨join, onp, _⟩ := cyclicBoundarySide_real p ⟨n, by omega⟩ hn
      exact (step (cyclicBoundaryEdge p n) onp _ _ (edgeJoins_finish _ _ _ join)
        (edgeJoins_start _ _ _ join)).trans (ih (by omega) (le_trans (edgeJoins_start _ _ _ join) (show Site.edge (cyclicBoundaryEdge p n) ≤ Site.face p from onp)))
  obtain ⟨i,hi,rfl⟩ := selectedV737Cover p v hv
  obtain ⟨j,hj,rfl⟩ := selectedV737Cover p w hw
  exact (walk i.val hi.le hv).trans (walk j.val hj.le hw).symm

variable {X Y : SelectedV721Object A B}
variable (z : selectedV720Zero A B X.family X.glue)
variable (l : ∀ v, X.family (Site.vertex v) ⟶ Y.family (Site.vertex v))

local notation "pushV" => selectedV736Push A B (X := X) (Y := Y) z l

def selectedV737Edges : Prop :=
  ∀ e : Edge, pushV (Site.edge e) (edgeEndpoints e).1 (Or.inl rfl) =
    pushV (Site.edge e) (edgeEndpoints e).2 (Or.inr rfl)

theorem selectedV737Square (s : Site) (v : Dart) (h : Site.vertex v ≤ s) :
    (selectedV706Restrict A B h).map (l v) ≫ Y.glue _ _ h =
      X.glue _ _ h ≫ pushV s v h := by
  letI := (selectedV720Iso A B X.family X.glue).mp z _ _ h
  unfold selectedV736Push
  rw [IsIso.hom_inv_id_assoc]

theorem selectedV737Match :
    selectedV736Match A B (X := X) (Y := Y) z l ↔
      selectedV737Edges A B (X := X) (Y := Y) z l := by
  constructor
  · exact fun m e => m (Site.edge e) (edgeEndpoints e).1 (edgeEndpoints e).2 (Or.inl rfl) (Or.inr rfl)
  intro m
  have pair (e : Edge) (v w : Dart) (h : Site.vertex v ≤ Site.edge e)
      (j : Site.vertex w ≤ Site.edge e) :
      pushV (Site.edge e) v h = pushV (Site.edge e) w j := by
    change v = (edgeEndpoints e).1 ∨ v = (edgeEndpoints e).2 at h
    change w = (edgeEndpoints e).1 ∨ w = (edgeEndpoints e).2 at j
    rcases h with rfl | rfl <;> rcases j with rfl | rfl
    · rfl
    · exact m e
    · exact (m e).symm
    · rfl
  intro s v w h j
  cases s with
  | vertex u =>
    change v = u at h
    change w = u at j
    subst v
    subst w
    rfl
  | edge e => exact pair e v w h j
  | face p =>
    refine selectedV737Connected p (pushV (Site.face p)) ?_ v w h j
    intro e k x y hx hy
    letI := (selectedV720Iso A B X.family X.glue).mp z _ _ k
    have sq := selectedV737Square A B (X := X) (Y := Y) z l
    have u := selectedV736Chain A B (X := X) (Y := Y) z hx k (l x) _ _
      (sq _ x hx) (sq _ x (le_trans hx k))
    have t := selectedV736Chain A B (X := X) (Y := Y) z hy k (l y) _ _
      (sq _ y hy) (sq _ y (le_trans hy k))
    apply (cancel_epi (X.glue _ _ k)).mp
    rw [← u, ← t, pair e x y hx hy]

theorem selectedV737Lift :
    selectedV737Edges A B (X := X) (Y := Y) z l ↔
      ∃! f : X ⟶ Y, ∀ v, f.val (Site.vertex v) = l v :=
  (selectedV737Match A B (X := X) (Y := Y) z l).symm.trans
    (selectedV736Lift A B (X := X) (Y := Y) z l)


variable (D : SelectedV721Object A B)
local notation "R₇" => selectedV722Comparison A B

theorem selectedV737Entrance :
    (∃ U, Nonempty ((R₇).obj U ⟶ D)) ↔
      ∃ U, ∃ f : ∀ v, ((R₇).obj U).family (Site.vertex v) ⟶ D.family (Site.vertex v),
        selectedV737Edges A B (X := (R₇).obj U) (Y := D) (selectedV727Zero A B U) f := by
  rw [selectedV736Entrance]
  apply exists_congr
  intro U
  constructor
  · rintro ⟨⟨f,h⟩⟩
    exact ⟨f,(selectedV737Match A B (X := (R₇).obj U) (Y := D) (selectedV727Zero A B U) f).mp h⟩
  · rintro ⟨f,h⟩
    exact ⟨⟨f,(selectedV737Match A B (X := (R₇).obj U) (Y := D) (selectedV727Zero A B U) f).mpr h⟩⟩

/-- A terminal entrance can be tested solely against edge-compatible families. -/
theorem selectedV737Universal (G : SelectedV688Space selectedV688GlobalH A B)
    (r : (R₇).obj G ⟶ D) :
    (∀ U, ∀ f : (R₇).obj U ⟶ D, ∃! g : U ⟶ G, (R₇).map g ≫ r = f) ↔
    (∀ U, ∀ f : ∀ v, ((R₇).obj U).family (Site.vertex v) ⟶ D.family (Site.vertex v),
      selectedV737Edges A B (X := (R₇).obj U) (Y := D) (selectedV727Zero A B U) f →
      ∃! g : U ⟶ G, ∀ v, ((R₇).map g ≫ r).val (Site.vertex v) = f v) := by
  constructor
  · intro univ U f hf
    obtain ⟨t,ht,ut⟩ := (selectedV737Lift A B (X := (R₇).obj U) (Y := D)
      (selectedV727Zero A B U) f).mp hf
    obtain ⟨g,hg,ug⟩ := univ U t
    exact ⟨g, by intro v; rw [hg]; exact ht v, fun k hk => ug k (ut _ hk)⟩
  · intro test U t
    let f := fun v => t.val (Site.vertex v)
    have h := (selectedV737Lift A B (X := (R₇).obj U) (Y := D)
      (selectedV727Zero A B U) f).mpr
      ⟨t,fun _ => rfl,fun k hk => selectedV736Ext A B (selectedV727Zero A B U) k t hk⟩
    obtain ⟨g,hg,ug⟩ := test U f h
    refine ⟨g, selectedV736Ext A B (selectedV727Zero A B U) _ _ hg, ?_⟩
    intro k hk
    apply ug
    rw [hk]
    exact fun _ => rfl

variable (q : SelectedV623Flag) (e : Edge)

abbrev SelectedV737Support (p : SelectedV623Flag) :=
  {s : Site // s ≤ Site.face (selectedV623Face p)}

def selectedV737Cost (s : SelectedV737Support q) : Nat :=
  selectedV720Weight A B D.family D.glue s.property ⟨q,le_rfl⟩ e

def selectedV737Budget : Nat := by
  classical
  exact Finset.univ.sup (selectedV737Cost A B D q e)

def selectedV737Potential (a' : SelectedV737Support q → Nat) : Prop :=
  ∀ s t : SelectedV737Support q, ∀ h : s.val ≤ t.val,
    a' t = a' s + selectedV720Weight A B D.family D.glue h ⟨q,t.property⟩ e

theorem selectedV737Bound (s : SelectedV737Support q) :
    selectedV737Cost A B D q e s ≤ selectedV737Budget A B D q e := by
  classical
  exact Finset.le_sup (f := selectedV737Cost A B D q e) (Finset.mem_univ s)

theorem selectedV737Classify (M : Nat) :
    selectedV737Budget A B D q e ≤ M ↔
      ∃! a' : SelectedV737Support q → Nat, selectedV737Potential A B D q e a' ∧
        a' ⟨Site.face (selectedV623Face q),le_rfl⟩ = M := by
  classical
  let top : SelectedV737Support q := ⟨Site.face (selectedV623Face q),le_rfl⟩
  constructor
  · intro hM
    refine ⟨fun s => M - selectedV737Cost A B D q e s, ⟨?_,?_⟩,?_⟩
    · intro s t h
      have add : selectedV737Cost A B D q e s =
          selectedV720Weight A B D.family D.glue h ⟨q,t.property⟩ e +
            selectedV737Cost A B D q e t :=
        selectedV720Add A B D.family D.glue h t.property ⟨q,le_rfl⟩ e
      have hs := (selectedV737Bound A B D q e s).trans hM
      change M - selectedV737Cost A B D q e t = M - selectedV737Cost A B D q e s +
        selectedV720Weight A B D.family D.glue h ⟨q,t.property⟩ e
      omega
    · have hz : selectedV737Cost A B D q e top = 0 :=
        selectedV720Diagonal A B D.family D.glue _ ⟨q,le_rfl⟩ e
      change M - selectedV737Cost A B D q e top = M
      rw [hz,Nat.sub_zero]
    · intro b' hb
      funext s
      have eq : M = b' s + selectedV737Cost A B D q e s :=
        hb.2.symm.trans (hb.1 s top s.property)
      exact (congrArg (fun n => n - selectedV737Cost A B D q e s) eq).trans
        (Nat.add_sub_cancel _ _) |>.symm
  · rintro ⟨a',⟨ha,hm⟩,_⟩
    unfold selectedV737Budget
    apply Finset.sup_le
    intro s _
    have eq : M = a' s + selectedV737Cost A B D q e s :=
      hm.symm.trans (ha s top s.property)
    omega

theorem selectedV737Necessary (U : SelectedV688Space selectedV688GlobalH A B)
    (r : (R₇).obj U ⟶ D) :
    selectedV737Budget A B D q e ≤
      selectedV718Weight A B (Site.face (selectedV623Face q)) (r.val (Site.face (selectedV623Face q))) ⟨q,le_rfl⟩ e := by
  classical
  unfold selectedV737Budget
  apply Finset.sup_le
  intro s _
  rw [selectedV722Transfer A B U D r s.property ⟨q,le_rfl⟩ e]
  exact Nat.le_add_left _ _

theorem selectedV737Realized (U : SelectedV688Space selectedV688GlobalH A B)
    (r : (R₇).obj U ⟶ D) :
    selectedV737Potential A B D q e
      (fun s => selectedV718Weight A B s.val (r.val s.val) ⟨q,s.property⟩ e) :=
  fun _ t h => selectedV722Transfer A B U D r h ⟨q,t.property⟩ e

#print axioms selectedV737Cover
#print axioms selectedV737Connected
#print axioms selectedV737Edges
#print axioms selectedV737Square
#print axioms selectedV737Match
#print axioms selectedV737Lift
#print axioms selectedV737Entrance
#print axioms selectedV737Universal
#print axioms SelectedV737Support
#print axioms selectedV737Cost
#print axioms selectedV737Budget
#print axioms selectedV737Potential
#print axioms selectedV737Bound
#print axioms selectedV737Classify
#print axioms selectedV737Necessary
#print axioms selectedV737Realized
end
end KUOS.Architecture.QiC60SharedEdgeV737
