import KUOS.Architecture.QiC60CoherentDescentV7_21

/-! A two-stage section with unit comparison weight, realized by a general frame.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV722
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

def selectedV722Comparison :=
  selectedV713Comparison A B ⋙ selectedV721Include A B

theorem selectedV722Transfer (U : SelectedV688Space selectedV688GlobalH A B)
    (D : SelectedV721Object A B) (r : (selectedV722Comparison A B).obj U ⟶ D)
    {s t : Site} (h : s ≤ t) (q : SelectedV623Over t) (e : Edge) :
    selectedV718Weight A B t (r.val t) q e =
      selectedV718Weight A B s (r.val s) (selectedV623Include h q) e +
        selectedV720Weight A B D.family D.glue h q e :=
  selectedV719Left A B h (r.val s) (r.val t) ((selectedV713Object A B U).glue s t h).hom
    (D.glue s t h) q e (by infer_instance)

open scoped Classical in
def selectedV722Stage (p : SelectedV623Flag) (s : Site) : Bool :=
  if Site.face (selectedV623Face p) ≤ s then true else false

theorem selectedV722Mono (p : SelectedV623Flag) {s t : Site} (h : s ≤ t) :
    selectedV722Stage p s = true → selectedV722Stage p t = true := by
  unfold selectedV722Stage
  intro z
  by_cases a : Site.face (selectedV623Face p) ≤ s
  · exact if_pos (le_trans a h)
  · rw [if_neg a] at z
    exact False.elim (Bool.false_ne_true z)

variable (X : SelectedV685Global A.steps B.steps)

def selectedV722Level : Bool → SelectedV685Global A.steps B.steps
  | false => fun q => selectedV695Before (X q)
  | true => fun q => selectedV695After (X q)

def selectedV722Arrow : ∀ (i j : Bool), (i = true → j = true) →
    (selectedV722Level A B X i ⟶ selectedV722Level A B X j)
  | false, false, _ => 𝟙 _
  | false, true, _ => fun q => selectedV695Move (X q)
  | true, false, h => False.elim (Bool.false_ne_true (h rfl))
  | true, true, _ => 𝟙 _

def selectedV722At (s : Site) :=
  selectedV688GlobalSingle A B ⋙ selectedV706Project A B s

theorem selectedV722Chain (s : Site) (i j l : Bool)
    (h : i = true → j = true) (k : j = true → l = true) :
    (selectedV722At A B s).map (selectedV722Arrow A B X i j h) ≫
      (selectedV722At A B s).map (selectedV722Arrow A B X j l k) =
    (selectedV722At A B s).map (selectedV722Arrow A B X i l (fun z => k (h z))) := by
  rw [← Functor.map_comp]
  cases i <;> cases j <;> cases l
  all_goals first
    | exact False.elim (Bool.false_ne_true (h rfl))
    | exact False.elim (Bool.false_ne_true (k rfl))
    | exact congrArg (selectedV722At A B s).map (Category.id_comp _)
    | exact congrArg (selectedV722At A B s).map (Category.comp_id _)

def selectedV722Section (p : SelectedV623Flag) : SelectedV721Object A B where
  family s := (selectedV722At A B s).obj (selectedV722Level A B X (selectedV722Stage p s))
  glue s t h := (selectedV722At A B t).map (selectedV722Arrow A B X
    (selectedV722Stage p s) (selectedV722Stage p t) (selectedV722Mono p h))
  coherent := by
    intro s t u h k
    exact (selectedV722Chain A B X u _ _ _ (selectedV722Mono p h)
      (selectedV722Mono p k)).trans (Category.id_comp _).symm

def selectedV722Frame (p : SelectedV623Flag) :
    (selectedV722Comparison A B).obj ((selectedV688GlobalSingle A B).obj
      (selectedV722Level A B X false)) ⟶ selectedV722Section A B X p :=
  ⟨fun s => (selectedV722At A B s).map (selectedV722Arrow A B X false
      (selectedV722Stage p s) (fun z => False.elim (Bool.false_ne_true z))), by
    intro s t h
    exact (selectedV722Chain A B X t false _ _ (fun z => False.elim (Bool.false_ne_true z))
      (selectedV722Mono p h)).trans (Category.id_comp _).symm⟩

theorem selectedV722Cross (t : Site) (i j : Bool) (h : i = true → j = true)
    (hi : i = false) (hj : j = true) (q : SelectedV623Over t) (e : Edge) :
    selectedV718Weight A B t ((selectedV722At A B t).map
      (selectedV722Arrow A B X i j h)) q e = 1 := by
  subst i
  subst j
  exact (Nat.zero_add _).trans (selectedV695MoveWeight (X q.val) e)

theorem selectedV722Unit (p : SelectedV623Flag)
    (q : SelectedV623Over (Site.face (selectedV623Face p))) (e : Edge) :
    selectedV720Weight A B (selectedV722Section A B X p).family
      (selectedV722Section A B X p).glue (selectedV623Flag_supported p) q e = 1 := by
  have hn : ¬ Site.face (selectedV623Face p) ≤ Site.edge p.1 := by
    intro h
    have he := le_antisymm h (selectedV623Flag_supported p)
    cases he
  exact selectedV722Cross A B X _ _ _ (selectedV722Mono p (selectedV623Flag_supported p))
    (by unfold selectedV722Stage; exact if_neg hn) (by unfold selectedV722Stage; exact if_pos (le_refl _)) q e

theorem selectedV722Separation (p : SelectedV623Flag) :
    (∃ U, Nonempty ((selectedV722Comparison A B).obj U ⟶ selectedV722Section A B X p)) ∧
    ∀ V, IsEmpty (selectedV710Frame A B (selectedV722Section A B X p).family V) := by
  refine ⟨⟨_, ⟨selectedV722Frame A B X p⟩⟩, ?_⟩
  exact selectedV720Obstruction A B (selectedV722Section A B X p).family
    (selectedV722Section A B X p).glue (selectedV623Flag_supported p) ⟨p,le_refl _⟩ p.1
    (lt_of_lt_of_eq Nat.zero_lt_one (selectedV722Unit A B X p ⟨p,le_refl _⟩ p.1).symm)

theorem selectedV722Proper (w : Nonempty (SelectedV685Global A.steps B.steps)) :
    ¬ (selectedV721Include A B).EssSurj := by
  intro h
  obtain ⟨Y⟩ := w
  obtain ⟨p⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  have z := (selectedV721Image A B (selectedV722Section A B Y p)).mp (h.mem_essImage _)
  exact Nat.zero_ne_one ((z _ _ (selectedV623Flag_supported p) ⟨p,le_refl _⟩ p.1).symm.trans
    (selectedV722Unit A B Y p ⟨p,le_refl _⟩ p.1))

def selectedV722Vertex (n : Fin 9) : SelectedV688Vertex n n :=
  ⟨selectedV667Unit n, selectedV671StepsOf _⟩

theorem selectedV722Closed :
    ∃ T : SelectedV688Vertex 0 0, ¬ (selectedV721Include T T).EssSurj ∧
      ∃ D : SelectedV721Object T T,
        (∃ (s t : Site) (h : s ≤ t) (q : SelectedV623Over t) (e : Edge),
          selectedV720Weight T T D.family D.glue h q e = 1) ∧
        (∃ U, Nonempty ((selectedV722Comparison T T).obj U ⟶ D)) ∧
        ∀ V, IsEmpty (selectedV710Frame T T D.family V) := by
  let T := selectedV722Vertex 0
  let Y := selectedV685SelfGlobal T.steps
  obtain ⟨p⟩ : Nonempty SelectedV623Flag :=
    Fintype.card_pos_iff.mp (by rw [selectedV623Flag_card]; decide)
  exact ⟨T, selectedV722Proper T T ⟨Y⟩, selectedV722Section T T Y p,
    ⟨_, _, selectedV623Flag_supported p, ⟨p,le_refl _⟩, p.1,
      selectedV722Unit T T Y p ⟨p,le_refl _⟩ p.1⟩, selectedV722Separation T T Y p⟩

#print axioms selectedV722Comparison
#print axioms selectedV722Transfer
#print axioms selectedV722Stage
#print axioms selectedV722Mono
#print axioms selectedV722Level
#print axioms selectedV722Arrow
#print axioms selectedV722At
#print axioms selectedV722Chain
#print axioms selectedV722Section
#print axioms selectedV722Frame
#print axioms selectedV722Cross
#print axioms selectedV722Unit
#print axioms selectedV722Separation
#print axioms selectedV722Proper
#print axioms selectedV722Vertex
#print axioms selectedV722Closed
end
end KUOS.Architecture.QiC60SharedEdgeV722
