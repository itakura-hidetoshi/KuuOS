import KUOS.Architecture.QiC60StrictBudgetGapV7_40
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Nat.Find

/-! Factor budgets and simultaneous saturation. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV740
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



section Factors
variable {A B}

/-- Factor zero is the last edge. Out-of-range entries vanish. -/
def selectedV741Part (s : Site) {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    {x y : selectedV688Fibre (selectedV700Site s) p} → (x ⟶ y) →
    SelectedV623Over s → Edge → Nat → Nat
  | _, .nil, _, _, _, _, _, _ => 0
  | _, .cons _ _, _, _, f, q, e, 0 => selectedV685ComponentWeight (f.2 q) e
  | _, .cons p _, _, _, f, q, e, n+1 => selectedV741Part s p f.1 q e n

def selectedV741Charge (s : Site) {U : SelectedV688Vertex a b} :
    {V : SelectedV688Vertex a b} → (p : Quiver.Path U V) →
    selectedV688Fibre (selectedV700Site s) p → SelectedV623Over s →
    SelectedV658Generator → Nat → Nat
  | _, .nil, _, _, _, _ => 0
  | _, .cons _ _, x, q, g, 0 => selectedV696Outer (x.2 q) g
  | _, .cons p _, x, q, g, n+1 => selectedV741Charge s p x.1 q g n

theorem selectedV741Fibre (s : Site) (p : Quiver.Path A B)
    (x y : selectedV688Fibre (selectedV700Site s) p) (f : x ⟶ y)
    (q : SelectedV623Over s) (g : SelectedV658Generator) :
    (∑ n ∈ Finset.range p.length, selectedV741Part s p f q g.1 n) =
      selectedV700Weight s p f q g.1 ∧
    ∀ n, selectedV741Charge s p x q g n + selectedV741Part s p f q g.1 n =
      selectedV741Charge s p y q g n := by
  induction p with
  | nil => exact ⟨by simp [selectedV700Weight],fun _ => rfl⟩
  | cons p d ih =>
    have h := ih x.1 y.1 f.1
    constructor
    · rw [Quiver.Path.length_cons, Finset.sum_range_succ']
      exact congrArg (fun t => t + selectedV685ComponentWeight (f.2 q) g.1) h.1
    · intro n
      cases n with
      | zero => exact selectedV696Growth (f.2 q) g
      | succ n => exact h.2 n

def selectedV741Weight (s : Site) {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f : X ⟶ Y) : SelectedV623Over s → Edge → Nat → Nat := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  cases f with
  | mk f => exact selectedV741Part s p f

theorem selectedV741Read (s : Site) {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f : X ⟶ Y) (q : SelectedV623Over s) (g : SelectedV658Generator) :
    (∑ n ∈ Finset.range Y.1.length, selectedV741Weight s f q g.1 n) =
      selectedV718Weight A B s f q g.1 ∧
    ∀ n, selectedV741Charge s X.1 X.2 q g n + selectedV741Weight s f q g.1 n =
      selectedV741Charge s Y.1 Y.2 q g n := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨r,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun l : Quiver.Path A B =>
    (selectedV688Fibre (selectedV700Site s) l : Type)) ⟨p,x⟩ ⟨r,y⟩ at f
  cases f with
  | mk f => exact selectedV741Fibre s p _ _ f q g

theorem selectedV741Sum (s : Site) {X Y : SelectedV688Space (selectedV700Site s) A B}
    (f : X ⟶ Y) (q : SelectedV623Over s) (e : Edge) :
    (∑ n ∈ Finset.range Y.1.length, selectedV741Weight s f q e n) =
      selectedV718Weight A B s f q e := by
  obtain ⟨g,rfl⟩ := selectedV695Coverage e
  exact (selectedV741Read s f q g).1

theorem selectedV741Restrict {s t : Site} (h : s ≤ t)
    (X : SelectedV688Space (selectedV700Site s) A B)
    (q : SelectedV623Over t) (g : SelectedV658Generator) (n : Nat) :
    selectedV741Charge t X.1 ((selectedV700Restrict h X.1).obj X.2) q g n =
      selectedV741Charge s X.1 X.2 (selectedV623Include h q) g n := by
  rcases X with ⟨p,x⟩
  induction p generalizing n with
  | nil => rfl
  | cons p d ih =>
    cases n with
    | zero => rfl
    | succ n => exact ih n x.1

theorem selectedV741Same (U : SelectedV688Space selectedV688GlobalH A B)
    {s t : Site} (q : SelectedV623Flag) (i : s ≤ Site.face (selectedV623Face q))
    (j : t ≤ Site.face (selectedV623Face q)) (g : SelectedV658Generator) (n : Nat) :
    selectedV741Charge s U.1 ((selectedV700Project s U.1).obj U.2) ⟨q,i⟩ g n =
      selectedV741Charge t U.1 ((selectedV700Project t U.1).obj U.2) ⟨q,j⟩ g n := by
  rcases U with ⟨p,x⟩
  induction p generalizing n with
  | nil => rfl
  | cons p d ih =>
    cases n with
    | zero => rfl
    | succ n => exact ih n x.1

end Factors

variable (D : SelectedV721Object A B) (q : SelectedV623Flag) (e : Edge)
local notation "P₁" => Site.face (selectedV623Face q)

def selectedV741Cost (n : Nat) (s : SelectedV737Support q) : Nat :=
  selectedV741Weight P₁ (D.glue s.val P₁ s.property) ⟨q,le_rfl⟩ e n

def selectedV741Peak (n : Nat) : Nat := by
  classical
  exact Finset.univ.sup (selectedV741Cost A B D q e n)

def selectedV741Budget : Nat :=
  ∑ n ∈ (Finset.range (D.family (Site.face (selectedV623Face q))).1.length), selectedV741Peak A B D q e n

theorem selectedV741Bound (n : Nat) (s : SelectedV737Support q) :
    selectedV741Cost A B D q e n s ≤ selectedV741Peak A B D q e n := by
  classical
  exact Finset.le_sup (f := selectedV741Cost A B D q e n) (Finset.mem_univ s)

theorem selectedV741Max {I : Type} [Fintype I] (i : I) (f : I → Nat) :
    ∃ j, Finset.univ.sup f = f j := by
  obtain ⟨j,_,h⟩ := Finset.exists_mem_eq_sup Finset.univ ⟨i,Finset.mem_univ i⟩ f
  exact ⟨j,h⟩

theorem selectedV741CostSum (s : SelectedV737Support q) :
    (∑ n ∈ (Finset.range (D.family (Site.face (selectedV623Face q))).1.length), selectedV741Cost A B D q e n s) = selectedV737Cost A B D q e s :=
  selectedV741Sum P₁ (D.glue s.val P₁ s.property) ⟨q,le_rfl⟩ e

theorem selectedV741Numeric :
    selectedV737Budget A B D q e ≤ selectedV741Budget A B D q e := by
  classical
  unfold selectedV737Budget
  apply Finset.sup_le
  intro s _
  rw [← selectedV741CostSum]
  exact Finset.sum_le_sum fun n _ => selectedV741Bound A B D q e n s

theorem selectedV741Simultaneous :
    selectedV737Budget A B D q e = selectedV741Budget A B D q e ↔
      ∃ s : SelectedV737Support q, ∀ n ∈ (Finset.range (D.family (Site.face (selectedV623Face q))).1.length),
        selectedV741Cost A B D q e n s = selectedV741Peak A B D q e n := by
  classical
  have aux (s : SelectedV737Support q) :
      selectedV737Cost A B D q e s = selectedV741Budget A B D q e ↔
      ∀ n ∈ (Finset.range (D.family (Site.face (selectedV623Face q))).1.length), selectedV741Cost A B D q e n s = selectedV741Peak A B D q e n := by
    rw [← selectedV741CostSum]
    exact Finset.sum_eq_sum_iff_of_le (s := (Finset.range (D.family (Site.face (selectedV623Face q))).1.length)) (fun n _ => selectedV741Bound A B D q e n s)
  constructor
  · intro h
    obtain ⟨s,hs⟩ := selectedV741Max (⟨P₁,le_rfl⟩ : SelectedV737Support q) (selectedV737Cost A B D q e)
    change selectedV737Budget A B D q e = selectedV737Cost A B D q e s at hs
    exact ⟨s,(aux s).mp (hs.symm.trans h)⟩
  · rintro ⟨s,hs⟩
    exact Nat.le_antisymm (selectedV741Numeric A B D q e)
      (((aux s).mpr hs).symm.le.trans (selectedV737Bound A B D q e s))

theorem selectedV741Difference (g : SelectedV658Generator) (n : Nat)
    (s : SelectedV737Support q) :
    selectedV741Charge s.val (D.family s.val).1 (D.family s.val).2 ⟨q,s.property⟩ g n +
      selectedV741Cost A B D q g.1 n s =
    selectedV741Charge P₁ (D.family P₁).1 (D.family P₁).2 ⟨q,le_rfl⟩ g n := by
  have h := (selectedV741Read P₁ (D.glue s.val P₁ s.property) ⟨q,le_rfl⟩ g).2 n
  exact (congrArg (fun z => z + selectedV741Cost A B D q g.1 n s)
    (selectedV741Restrict s.property (D.family s.val) ⟨q,le_rfl⟩ g n).symm).trans h

section Entrance
variable (U : SelectedV688Space selectedV688GlobalH A B) (r : (selectedV722Comparison A B).obj U ⟶ D)

theorem selectedV741Transfer (n : Nat) (s : SelectedV737Support q) :
    selectedV741Weight P₁ (r.val P₁) ⟨q,le_rfl⟩ e n =
      selectedV741Weight s.val (r.val s.val) ⟨q,s.property⟩ e n +
        selectedV741Cost A B D q e n s := by
  obtain ⟨g,rfl⟩ := selectedV695Coverage e
  have h := (selectedV741Read s.val (r.val s.val) ⟨q,s.property⟩ g).2 n
  have k := (selectedV741Read P₁ (r.val P₁) ⟨q,le_rfl⟩ g).2 n
  have d := selectedV741Difference A B D q g n s
  have eq : selectedV741Charge s.val (((selectedV722Comparison A B).obj U).family s.val).1
      (((selectedV722Comparison A B).obj U).family s.val).2 ⟨q,s.property⟩ g n =
    selectedV741Charge P₁ (((selectedV722Comparison A B).obj U).family P₁).1
      (((selectedV722Comparison A B).obj U).family P₁).2 ⟨q,le_rfl⟩ g n :=
    selectedV741Same U q s.property le_rfl g n
  omega

theorem selectedV741PeakLe (n : Nat) :
    selectedV741Peak A B D q e n ≤ selectedV741Weight P₁ (r.val P₁) ⟨q,le_rfl⟩ e n := by
  classical
  unfold selectedV741Peak
  apply Finset.sup_le
  intro s _
  rw [selectedV741Transfer A B D q e U r n s]
  exact Nat.le_add_left _ _

theorem selectedV741Necessary :
    selectedV741Budget A B D q e ≤ selectedV718Weight A B P₁ (r.val P₁) ⟨q,le_rfl⟩ e := by
  rw [← selectedV741Sum]
  exact Finset.sum_le_sum fun n _ => selectedV741PeakLe A B D q e U r n

theorem selectedV741Sharp :
    selectedV741Budget A B D q e = selectedV718Weight A B P₁ (r.val P₁) ⟨q,le_rfl⟩ e ↔
      ∀ n ∈ (Finset.range (D.family (Site.face (selectedV623Face q))).1.length), ∃ s : SelectedV737Support q,
        selectedV741Weight s.val (r.val s.val) ⟨q,s.property⟩ e n = 0 := by
  rw [← selectedV741Sum]
  classical
  refine (Finset.sum_eq_sum_iff_of_le (s := (Finset.range (D.family (Site.face (selectedV623Face q))).1.length))
    (fun n _ => selectedV741PeakLe A B D q e U r n)).trans ?_
  constructor
  · intro h n hn
    obtain ⟨s,hs⟩ := selectedV741Max (⟨P₁,le_rfl⟩ : SelectedV737Support q)
      (selectedV741Cost A B D q e n)
    change selectedV741Peak A B D q e n = _ at hs
    refine ⟨s,?_⟩
    have eq := h n hn
    have k := selectedV741Transfer A B D q e U r n s
    omega
  · intro h n hn
    obtain ⟨s,hs⟩ := h n hn
    exact Nat.le_antisymm (selectedV741PeakLe A B D q e U r n) (by
      rw [selectedV741Transfer A B D q e U r n s,hs,Nat.zero_add]
      exact selectedV741Bound A B D q e n s)

end Entrance

def selectedV741Realized (m : Nat) : Prop :=
  ∃ U, ∃ r : (selectedV722Comparison A B).obj U ⟶ D, selectedV718Weight A B P₁ (r.val P₁) ⟨q,le_rfl⟩ e = m

theorem selectedV741Minimum (h : ∃ U, Nonempty ((selectedV722Comparison A B).obj U ⟶ D)) :
    ∃! m, selectedV741Realized A B D q e m ∧
      (∀ k, selectedV741Realized A B D q e k → m ≤ k) ∧
      selectedV737Budget A B D q e ≤ selectedV741Budget A B D q e ∧
      selectedV741Budget A B D q e ≤ m := by
  classical
  obtain ⟨U,⟨r⟩⟩ := h
  have ex : ∃ m, selectedV741Realized A B D q e m := ⟨_,U,r,rfl⟩
  have hs := Nat.find_spec ex
  refine ⟨Nat.find ex,⟨hs,fun _ hk => Nat.find_min' ex hk,
    selectedV741Numeric A B D q e,?_⟩,?_⟩
  · obtain ⟨V,f,hf⟩ := hs
    exact (selectedV741Necessary A B D q e V f).trans hf.le
  · intro k hk
    exact Nat.le_antisymm (hk.2.1 _ hs) (Nat.find_min' ex hk.1)

section Example
variable (Y : SelectedV685Global A.steps A.steps) (v w : Dart)
variable (hv : Site.vertex v ≤ Site.face (selectedV623Face q))
variable (hw : Site.vertex w ≤ Site.face (selectedV623Face q))

include hv hw in
theorem selectedV741Pair :
    selectedV741Budget A A (selectedV740Pair A Y v w) q e = 2 := by
  obtain ⟨U,r,hr⟩ := selectedV740Attain A Y v w q
  apply Nat.le_antisymm ((selectedV741Necessary A A (selectedV740Pair A Y v w) q e U r).trans (hr e).le)
  obtain ⟨g,rfl⟩ := selectedV695Coverage e
  let C := fun i : Bool => selectedV696Outer (selectedV722Level A A Y i q) g
  have shift : C false + 1 = C true := selectedV740Shift A Y q g
  have top (u : Dart) : selectedV740Stage u P₁ = true := by
    unfold selectedV740Stage
    exact if_neg (by intro he; cases he)
  have bot (u : Dart) : selectedV740Stage u (Site.vertex u) = false := by
    unfold selectedV740Stage
    exact if_pos rfl
  have k := selectedV741Difference A A (selectedV740Pair A Y v w) q g 0 ⟨_,hw⟩
  have l := selectedV741Difference A A (selectedV740Pair A Y v w) q g 1 ⟨_,hv⟩
  change C (selectedV740Stage w (Site.vertex w)) +
    selectedV741Cost A A (selectedV740Pair A Y v w) q g.1 0 ⟨_,hw⟩ = C (selectedV740Stage w P₁) at k
  change C (selectedV740Stage v (Site.vertex v)) +
    selectedV741Cost A A (selectedV740Pair A Y v w) q g.1 1 ⟨_,hv⟩ = C (selectedV740Stage v P₁) at l
  rw [bot w,top w] at k
  rw [bot v,top v] at l
  have h₀ := selectedV741Bound A A (selectedV740Pair A Y v w) q g.1 0 ⟨_,hw⟩
  have h₁ := selectedV741Bound A A (selectedV740Pair A Y v w) q g.1 1 ⟨_,hv⟩
  change 2 ≤ ∑ n ∈ Finset.range (1 + 1), selectedV741Peak A A (selectedV740Pair A Y v w) q g.1 n
  rw [Finset.sum_range_succ,Finset.sum_range_one]
  omega

end Example

theorem selectedV741Gap :
    ∃ (T : SelectedV688Vertex 0 0) (X : SelectedV721Object T T) (p : SelectedV623Flag),
      (∀ e, selectedV737Budget T T X p e = 1 ∧ selectedV741Budget T T X p e = 2) ∧
      (∃ U, ∃ f : (selectedV722Comparison T T).obj U ⟶ X, ∀ e,
        selectedV718Weight T T (Site.face (selectedV623Face p))
          (f.val (Site.face (selectedV623Face p))) ⟨p,le_rfl⟩ e = 2) := by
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
  exact ⟨T,D,q,fun e => ⟨selectedV740Budget T Y v w n q hv e,
    selectedV741Pair T q e Y v w hv hw⟩,selectedV740Attain T Y v w q⟩

#print axioms selectedV741Part
#print axioms selectedV741Charge
#print axioms selectedV741Fibre
#print axioms selectedV741Weight
#print axioms selectedV741Read
#print axioms selectedV741Sum
#print axioms selectedV741Restrict
#print axioms selectedV741Same
#print axioms selectedV741Cost
#print axioms selectedV741Peak
#print axioms selectedV741Budget
#print axioms selectedV741Bound
#print axioms selectedV741Max
#print axioms selectedV741CostSum
#print axioms selectedV741Numeric
#print axioms selectedV741Simultaneous
#print axioms selectedV741Difference
#print axioms selectedV741Transfer
#print axioms selectedV741PeakLe
#print axioms selectedV741Necessary
#print axioms selectedV741Sharp
#print axioms selectedV741Realized
#print axioms selectedV741Minimum
#print axioms selectedV741Pair
#print axioms selectedV741Gap
end
end KUOS.Architecture.QiC60SharedEdgeV741
