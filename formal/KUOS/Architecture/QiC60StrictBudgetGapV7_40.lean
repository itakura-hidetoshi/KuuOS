import KUOS.Architecture.QiC60FlagwiseEntranceV7_39

/-! Simultaneous flag filling and strict numerical budget gap. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV740
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV737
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



section Factor
variable (P : Polygon)
local notation "H₄" => selectedV700Site (Site.face P)

theorem selectedV740Split {U V : SelectedV688Vertex a b}
    (p : Quiver.Path A U) (e : U ⟶ V)
    (X : ∀ s : Site, s ≤ Site.face P → selectedV688Fibre H₄ (p.cons e))
    (d : SelectedV739Arrows P X) :
    (∃ W, Nonempty (selectedV739Cone P X d W)) ↔
      (∃ W, Nonempty (selectedV739Cone P (C := selectedV688Fibre H₄ p)
        (fun s i => (X s i).1) (fun s t h k => (d s t h k).1) W)) ∧
      (∀ q : SelectedV623Over (Site.face P), ∃ W,
        Nonempty (selectedV739Cone P (C := SelectedV685Local U.steps V.steps q.val)
          (fun s i => (X s i).2 q) (fun s t h k => (d s t h k).2 q) W)) := by
  constructor
  · rintro ⟨W,⟨l⟩⟩
    let z := selectedV739Split A P p e X d W l
    exact ⟨⟨W.1,⟨z.1⟩⟩,fun q => ⟨W.2 q,⟨z.2 q⟩⟩⟩
  · rintro ⟨⟨W,⟨l⟩⟩,h⟩
    choose Y hy using h
    exact ⟨(W,Y),⟨(selectedV739Split A P p e X d (W,Y)).symm
      (l,fun q => Classical.choice (hy q))⟩⟩

end Factor

section Charge
variable {A B}
def selectedV740Total (s : Site) {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    selectedV688Fibre (selectedV700Site s) p → SelectedV623Over s → SelectedV658Generator → Nat
  | _, .nil, _, _, _ => 0
  | _, .cons p _, x, q, g =>
    selectedV740Total s p x.1 q g + selectedV696Outer (x.2 q) g

def selectedV740Last (s : Site) {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    selectedV688Fibre (selectedV700Site s) p → SelectedV623Over s → SelectedV658Generator → Nat
  | _, .nil, _, _, _ => 0
  | _, .cons _ _, x, q, g => selectedV696Outer (x.2 q) g

theorem selectedV740Fibre (s : Site) (p : Quiver.Path A B)
    (x y : selectedV688Fibre (selectedV700Site s) p) (f : x ⟶ y)
    (q : SelectedV623Over s) (g : SelectedV658Generator) :
    selectedV740Total s p x q g + selectedV700Weight s p f q g.1 = selectedV740Total s p y q g ∧
    selectedV740Last s p x q g ≤ selectedV740Last s p y q g ∧
    selectedV740Last s p y q g ≤ selectedV740Last s p x q g + selectedV700Weight s p f q g.1 := by
  induction p with
  | nil => exact ⟨rfl,le_rfl,le_rfl⟩
  | cons p e ih =>
    have h := (ih x.1 y.1 f.1).1
    have k := selectedV696Growth (f.2 q) g
    simp only [selectedV740Total,selectedV740Last,selectedV700Weight]
    omega

theorem selectedV740Growth (s : Site) {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f : X ⟶ Y) (q : SelectedV623Over s) (g : SelectedV658Generator) :
    selectedV740Total s X.1 X.2 q g + selectedV718Weight A B s f q g.1 =
      selectedV740Total s Y.1 Y.2 q g ∧
    selectedV740Last s X.1 X.2 q g ≤ selectedV740Last s Y.1 Y.2 q g ∧
    selectedV740Last s Y.1 Y.2 q g ≤
      selectedV740Last s X.1 X.2 q g + selectedV718Weight A B s f q g.1 := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  cases f with
  | mk f => exact selectedV740Fibre s p _ _ f q g

theorem selectedV740Same (U : SelectedV688Space selectedV688GlobalH A B)
    {s t : Site} (q : SelectedV623Flag) (i : s ≤ Site.face (selectedV623Face q))
    (j : t ≤ Site.face (selectedV623Face q)) (g : SelectedV658Generator) :
    selectedV740Last s U.1 ((selectedV700Project s U.1).obj U.2) ⟨q,i⟩ g =
      selectedV740Last t U.1 ((selectedV700Project t U.1).obj U.2) ⟨q,j⟩ g := by
  rcases U with ⟨p,x⟩
  cases p <;> rfl

end Charge

variable (X : SelectedV685Global A.steps B.steps)

open scoped Classical in
def selectedV740Stage (v : Dart) (s : Site) : Bool :=
  if s = Site.vertex v then false else true

theorem selectedV740Mono (v : Dart) {s t : Site} (h : s ≤ t) :
    selectedV740Stage v s = true → selectedV740Stage v t = true := by
  unfold selectedV740Stage
  by_cases ht : t = Site.vertex v
  · subst t
    have hs : s = Site.vertex v := by
      cases s with
      | vertex w => exact congrArg Site.vertex (show w = v from h)
      | edge e => exact False.elim h
      | face p => exact False.elim h
    subst s
    exact fun k => k
  · exact fun _ => if_neg ht

def selectedV740Section (v : Dart) : SelectedV721Object A B where
  family s := (selectedV722At A B s).obj (selectedV722Level A B X (selectedV740Stage v s))
  glue s t h := (selectedV722At A B t).map (selectedV722Arrow A B X
    (selectedV740Stage v s) (selectedV740Stage v t) (selectedV740Mono v h))
  coherent := by
    intro s t u h k
    exact (selectedV722Chain A B X u _ _ _ (selectedV740Mono v h)
      (selectedV740Mono v k)).trans (Category.id_comp _).symm

def selectedV740Frame (v : Dart) :
    (selectedV722Comparison A B).obj ((selectedV688GlobalSingle A B).obj
      (selectedV722Level A B X false)) ⟶ selectedV740Section A B X v :=
  ⟨fun s => (selectedV722At A B s).map (selectedV722Arrow A B X false
      (selectedV740Stage v s) (fun z => False.elim (Bool.false_ne_true z))), by
    intro s t h
    exact (selectedV722Chain A B X t false _ _ (fun z => False.elim (Bool.false_ne_true z))
      (selectedV740Mono v h)).trans (Category.id_comp _).symm⟩

theorem selectedV740Cost (v : Dart) (q : SelectedV623Flag) (e : Edge)
    (s : SelectedV737Support q) :
    selectedV737Cost A B (selectedV740Section A B X v) q e s =
      if s.val = Site.vertex v then 1 else 0 := by
  have aux (i j : Bool) (h : i = true → j = true) (hj : j = true) :
      selectedV718Weight A B (Site.face (selectedV623Face q))
        ((selectedV722At A B _).map (selectedV722Arrow A B X i j h)) ⟨q,le_rfl⟩ e =
        if i then 0 else 1 := by
    subst j
    cases i with
    | false => exact selectedV722Cross A B X _ _ _ h rfl rfl _ e
    | true =>
      have iso : IsIso ((selectedV722At A B (Site.face (selectedV623Face q))).map
          (selectedV722Arrow A B X true true h)) := by
        change IsIso ((selectedV722At A B (Site.face (selectedV623Face q))).map (𝟙 (selectedV722Level A B X true)))
        rw [(selectedV722At A B (Site.face (selectedV623Face q))).map_id]
        infer_instance
      exact (selectedV718Classification A B _ _).mp iso _ e
  refine (aux _ _ (selectedV740Mono v s.property) (by
    unfold selectedV740Stage
    exact if_neg (by intro h; cases h))).trans ?_
  unfold selectedV740Stage
  by_cases hs : s.val = Site.vertex v
  · rw [if_pos hs,if_pos hs] <;> rfl
  · rw [if_neg hs,if_neg hs] <;> rfl

section Pair
variable (Y : SelectedV685Global A.steps A.steps)
local notation "R₄" => selectedV722Comparison A A

def selectedV740Pair (v w : Dart) : SelectedV721Object A A :=
  selectedV724Object A A A (selectedV740Section A A Y v) (selectedV740Section A A Y w)

theorem selectedV740PairCost (v w : Dart) (q : SelectedV623Flag) (e : Edge)
    (s : SelectedV737Support q) :
    selectedV737Cost A A (selectedV740Pair A Y v w) q e s =
      (if s.val = Site.vertex v then 1 else 0) + (if s.val = Site.vertex w then 1 else 0) :=
  (selectedV724Weight A A A (selectedV740Section A A Y v) (selectedV740Section A A Y w)
    s.property ⟨q,le_rfl⟩ e).trans
    (congrArg₂ Nat.add (selectedV740Cost A A Y v q e s) (selectedV740Cost A A Y w q e s))

variable (v w : Dart) (ne : v ≠ w) (q : SelectedV623Flag)
variable (hv : Site.vertex v ≤ Site.face (selectedV623Face q))
variable (hw : Site.vertex w ≤ Site.face (selectedV623Face q))
local notation "D₄" => selectedV740Pair A Y v w
local notation "P₄" => Site.face (selectedV623Face q)

include ne hv in
theorem selectedV740Budget (e : Edge) : selectedV737Budget A A D₄ q e = 1 := by
  classical
  have n : Site.vertex v ≠ Site.vertex w := fun h => ne (Site.vertex.inj h)
  apply Nat.le_antisymm
  · unfold selectedV737Budget
    apply Finset.sup_le
    intro s _
    rw [selectedV740PairCost]
    by_cases h : s.val = Site.vertex v
    · rw [h,if_pos rfl,if_neg n]
    · rw [if_neg h]
      split <;> decide
  · have h := selectedV737Bound A A D₄ q e ⟨_,hv⟩
    rw [selectedV740PairCost] at h
    change (if Site.vertex v = Site.vertex v then 1 else 0) +
      (if Site.vertex v = Site.vertex w then 1 else 0) ≤ _ at h
    rw [if_pos rfl,if_neg n] at h
    exact h

theorem selectedV740At (s : Site) (i : s ≤ P₄) (g : SelectedV658Generator) :
    selectedV740Last s ((D₄).family s).1 ((D₄).family s).2 ⟨q,i⟩ g =
      selectedV696Outer (selectedV722Level A A Y (selectedV740Stage w s) q) g := by
  rfl

theorem selectedV740Shift (g : SelectedV658Generator) :
    selectedV696Outer (selectedV722Level A A Y false q) g + 1 =
      selectedV696Outer (selectedV722Level A A Y true q) g := by
  have h := selectedV696Growth (selectedV695Move (Y q)) g
  rw [selectedV695MoveWeight] at h
  exact h

include ne hv hw in
theorem selectedV740Lower (e : Edge) (U : SelectedV688Space selectedV688GlobalH A A)
    (r : (R₄).obj U ⟶ D₄) :
    2 ≤ selectedV718Weight A A P₄ (r.val P₄) ⟨q,le_rfl⟩ e := by
  obtain ⟨g,rfl⟩ := selectedV695Coverage e
  have n : Site.vertex v ≠ Site.vertex w := fun h => ne (Site.vertex.inj h)
  have h₁ := (selectedV740Growth (Site.vertex v) (r.val (Site.vertex v)) ⟨q,hv⟩ g).2.2
  have h₂ := (selectedV740Growth (Site.vertex w) (r.val (Site.vertex w)) ⟨q,hw⟩ g).2.1
  rw [selectedV740At A Y v w q _ hv,selectedV740Stage,if_neg n] at h₁
  rw [selectedV740At A Y v w q _ hw,selectedV740Stage,if_pos rfl] at h₂
  have eq : selectedV740Last (Site.vertex v) (((R₄).obj U).family (Site.vertex v)).1
      (((R₄).obj U).family (Site.vertex v)).2 ⟨q,hv⟩ g =
    selectedV740Last (Site.vertex w) (((R₄).obj U).family (Site.vertex w)).1
      (((R₄).obj U).family (Site.vertex w)).2 ⟨q,hw⟩ g :=
    selectedV740Same U q hv hw g
  have shift := selectedV740Shift A Y q g
  have cost := selectedV740PairCost A Y v w q g.1 ⟨_,hv⟩
  change selectedV737Cost A A D₄ q g.1 ⟨_,hv⟩ =
    (if Site.vertex v = Site.vertex v then 1 else 0) +
    (if Site.vertex v = Site.vertex w then 1 else 0) at cost
  rw [if_pos rfl,if_neg n] at cost
  rw [selectedV722Transfer A A U D₄ r hv ⟨q,le_rfl⟩ g.1]
  change 2 ≤ selectedV718Weight A A (Site.vertex v) (r.val (Site.vertex v)) ⟨q,hv⟩ g.1 +
    selectedV737Cost A A D₄ q g.1 ⟨_,hv⟩
  omega

theorem selectedV740Attain :
    ∃ U, ∃ r : (R₄).obj U ⟶ D₄,
      ∀ e, selectedV718Weight A A P₄ (r.val P₄) ⟨q,le_rfl⟩ e = 2 := by
  let Z := (selectedV688GlobalSingle A A).obj (selectedV722Level A A Y false)
  let U := (selectedV688Compose selectedV688GlobalH A A A).obj (Z,Z)
  let r : (R₄).obj U ⟶ D₄ := selectedV724Frame A A A
    (selectedV740Section A A Y v) (selectedV740Section A A Y w)
    (selectedV740Frame A A Y v) (selectedV740Frame A A Y w)
  refine ⟨U,r,?_⟩
  intro e
  obtain ⟨g,rfl⟩ := selectedV695Coverage e
  have h := (selectedV740Growth P₄ (r.val P₄) ⟨q,le_rfl⟩ g).1
  let C := fun i : Bool => selectedV696Outer (selectedV722Level A A Y i q) g
  change (0 + C false + C false) + selectedV718Weight A A P₄ (r.val P₄) ⟨q,le_rfl⟩ g.1 =
    0 + C (selectedV740Stage v P₄) + C (selectedV740Stage w P₄) at h
  have top (u : Dart) : selectedV740Stage u P₄ = true := by
    unfold selectedV740Stage
    exact if_neg (by intro he; cases he)
  rw [top v,top w] at h
  have k : C false + 1 = C true := selectedV740Shift A Y q g
  omega

end Pair

theorem selectedV740Endpoints (e : Edge) : (edgeEndpoints e).1 ≠ (edgeEndpoints e).2 := by
  revert e
  decide

theorem selectedV740Gap :
    ∃ (T : SelectedV688Vertex 0 0) (D : SelectedV721Object T T) (q : SelectedV623Flag),
      (∀ e, selectedV737Budget T T D q e = 1 ∧
        ∃! z : SelectedV737Support q → Nat, selectedV737Potential T T D q e z ∧
          z ⟨Site.face (selectedV623Face q),le_rfl⟩ = 1) ∧
      (∀ U, ∀ r : (selectedV722Comparison T T).obj U ⟶ D, ∀ e,
        2 ≤ selectedV718Weight T T (Site.face (selectedV623Face q))
          (r.val (Site.face (selectedV623Face q))) ⟨q,le_rfl⟩ e) ∧
      (∃ U, ∃ r : (selectedV722Comparison T T).obj U ⟶ D, ∀ e,
        selectedV718Weight T T (Site.face (selectedV623Face q))
          (r.val (Site.face (selectedV623Face q))) ⟨q,le_rfl⟩ e = 2) := by
  let T := selectedV722Vertex 0
  let Y := selectedV685SelfGlobal T.steps
  obtain ⟨q⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  let v := (edgeEndpoints q.1).1
  let w := (edgeEndpoints q.1).2
  have n : v ≠ w := selectedV740Endpoints q.1
  have hv : Site.vertex v ≤ Site.face (selectedV623Face q) :=
    le_trans (show Site.vertex v ≤ Site.edge q.1 from Or.inl rfl) (selectedV623Flag_supported q)
  have hw : Site.vertex w ≤ Site.face (selectedV623Face q) :=
    le_trans (show Site.vertex w ≤ Site.edge q.1 from Or.inr rfl) (selectedV623Flag_supported q)
  let D := selectedV740Pair T Y v w
  refine ⟨T,D,q,?_,fun U r e => selectedV740Lower T Y v w n q hv hw e U r,
    selectedV740Attain T Y v w q⟩
  intro e
  have k := selectedV740Budget T Y v w n q hv e
  exact ⟨k,(selectedV737Classify T T D q e 1).mp k.le⟩

#print axioms selectedV740Split
#print axioms selectedV740Total
#print axioms selectedV740Last
#print axioms selectedV740Fibre
#print axioms selectedV740Growth
#print axioms selectedV740Same
#print axioms selectedV740Stage
#print axioms selectedV740Mono
#print axioms selectedV740Section
#print axioms selectedV740Frame
#print axioms selectedV740Cost
#print axioms selectedV740Pair
#print axioms selectedV740PairCost
#print axioms selectedV740Budget
#print axioms selectedV740At
#print axioms selectedV740Shift
#print axioms selectedV740Lower
#print axioms selectedV740Attain
#print axioms selectedV740Endpoints
#print axioms selectedV740Gap
end
end KUOS.Architecture.QiC60SharedEdgeV740
