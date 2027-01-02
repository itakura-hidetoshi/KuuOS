import Lean
namespace Madhyamaka.Ch27V27
#eval Lean.versionString

def Effective {A B : Type} (p : A → Prop) (q : B → Prop) (R : A → B → Prop) (a : A) (b : B) : Prop :=
  p a ∧ q b ∧ R a b
def Cut {A B : Type} (R : A → B → Prop) (x : A) (y : B) (a : A) (b : B) : Prop :=
  R a b ∧ ¬ (a = x ∧ b = y)
def CutRow {A B : Type} (R : A → B → Prop) (x : A) (a : A) (b : B) : Prop :=
  R a b ∧ a ≠ x
def CutColumn {A B : Type} (R : A → B → Prop) (y : B) (a : A) (b : B) : Prop :=
  R a b ∧ b ≠ y
def Dom {A B : Type} (R : A → B → Prop) (a : A) : Prop := ∃ b, R a b
def Ran {A B : Type} (R : A → B → Prop) (b : B) : Prop := ∃ a, R a b
def SubRel {A B : Type} (R S : A → B → Prop) : Prop := ∀ a b, R a b → S a b

theorem effective_requires_relation {A B : Type} {p : A → Prop} {q : B → Prop}
    {R : A → B → Prop} {a b} (h : Effective p q R a b) : R a b := h.2.2
theorem effective_requires_subject {A B : Type} {p : A → Prop} {q : B → Prop}
    {R : A → B → Prop} {a b} (h : Effective p q R a b) : p a := h.1
theorem effective_requires_object {A B : Type} {p : A → Prop} {q : B → Prop}
    {R : A → B → Prop} {a b} (h : Effective p q R a b) : q b := h.2.1
theorem unavailable_object_masks_relation {A B : Type} (p : A → Prop) (R : A → B → Prop)
    (a : A) (b : B) : ¬ Effective p (fun _ => False) R a b :=
  fun h => h.2.1
theorem endpoints_not_relation :
    (fun _ : Bool => True) false ∧ (fun _ : Bool => True) true ∧
      ¬ Effective (fun _ => True) (fun _ => True) (fun a b : Bool => a = b) false true := by
  refine ⟨True.intro,True.intro,?_⟩
  intro h
  cases h.2.2
theorem stored_relation_not_effective :
    (fun a b : Bool => a = b) false false ∧
      ¬ Effective (fun _ => True) (fun _ => False) (fun a b : Bool => a = b) false false :=
  ⟨rfl,unavailable_object_masks_relation _ _ _ _⟩
theorem cut_subset {A B : Type} (R : A → B → Prop) (x : A) (y : B) :
    SubRel (Cut R x y) R := fun _ _ h => h.1
theorem cut_removed {A B : Type} (R : A → B → Prop) (x : A) (y : B) :
    ¬ Cut R x y x y := fun h => h.2 ⟨rfl,rfl⟩
theorem cut_other {A B : Type} (R : A → B → Prop) (x a : A) (y b : B)
    (h : ¬ (a = x ∧ b = y)) : Cut R x y a b ↔ R a b := ⟨fun k => k.1,fun k => ⟨k,h⟩⟩
theorem cut_other_subject {A B : Type} (R : A → B → Prop) (x a : A) (y b : B)
    (h : a ≠ x) : Cut R x y a b ↔ R a b := cut_other R x a y b (fun k => h k.1)
theorem cut_other_object {A B : Type} (R : A → B → Prop) (x a : A) (y b : B)
    (h : b ≠ y) : Cut R x y a b ↔ R a b := cut_other R x a y b (fun k => h k.2)
theorem cut_idempotent {A B : Type} (R : A → B → Prop) (x a : A) (y b : B) :
    Cut (Cut R x y) x y a b ↔ Cut R x y a b :=
  ⟨fun h => h.1,fun h => ⟨h,h.2⟩⟩
theorem cuts_commute {A B : Type} (R : A → B → Prop) (x z a : A) (y w b : B) :
    Cut (Cut R x y) z w a b ↔ Cut (Cut R z w) x y a b := by
  exact ⟨fun h => ⟨⟨h.1.1,h.2⟩,h.1.2⟩,fun h => ⟨⟨h.1.1,h.2⟩,h.1.2⟩⟩
theorem cut_row_removed {A B : Type} (R : A → B → Prop) (x : A) (b : B) :
    ¬ CutRow R x x b := fun h => h.2 rfl
theorem cut_column_removed {A B : Type} (R : A → B → Prop) (a : A) (y : B) :
    ¬ CutColumn R y a y := fun h => h.2 rfl
theorem cut_row_other {A B : Type} (R : A → B → Prop) (x a : A) (b : B) (h : a ≠ x) :
    CutRow R x a b ↔ R a b := ⟨fun k => k.1,fun k => ⟨k,h⟩⟩
theorem cut_column_other {A B : Type} (R : A → B → Prop) (a : A) (y b : B) (h : b ≠ y) :
    CutColumn R y a b ↔ R a b := ⟨fun k => k.1,fun k => ⟨k,h⟩⟩
theorem cut_row_implies_cut_edge {A B : Type} (R : A → B → Prop) (x a : A) (y b : B) :
    CutRow R x a b → Cut R x y a b := fun h => ⟨h.1,fun k => h.2 k.1⟩
theorem cut_col_implies_cut_edge {A B : Type} (R : A → B → Prop) (x a : A) (y b : B) :
    CutColumn R y a b → Cut R x y a b := fun h => ⟨h.1,fun k => h.2 k.2⟩
theorem cut_relation_not_delete_endpoints {A B : Type} (R : A → B → Prop) (p : A → Prop) (q : B → Prop)
    (x : A) (y : B) (hp : p x) (hq : q y) : p x ∧ q y ∧ ¬ Effective p q (Cut R x y) x y :=
  ⟨hp,hq,fun h => cut_removed R x y h.2.2⟩
theorem dom_monotone {A B : Type} {R S : A → B → Prop} (h : SubRel R S) (a : A) :
    Dom R a → Dom S a := fun ⟨b,k⟩ => ⟨b,h a b k⟩
theorem ran_monotone {A B : Type} {R S : A → B → Prop} (h : SubRel R S) (b : B) :
    Ran R b → Ran S b := fun ⟨a,k⟩ => ⟨a,h a b k⟩
theorem cut_dom_can_survive {A B : Type} (R : A → B → Prop) (x : A) (y z : B)
    (h : z ≠ y) (r : R x z) : Dom (Cut R x y) x :=
  ⟨z,(cut_other_object R x x y z h).mpr r⟩
theorem cut_ran_can_survive {A B : Type} (R : A → B → Prop) (x z : A) (y : B)
    (h : z ≠ x) (r : R z y) : Ran (Cut R x y) y :=
  ⟨z,(cut_other_subject R x z y y h).mpr r⟩

def diag (a b : Bool) : Prop := a = b
def anti (a b : Bool) : Prop := a ≠ b
def allEdges (_a _b : Bool) : Prop := True
def noEdges (_a _b : Bool) : Prop := False
theorem diag_full_dom (a : Bool) : Dom diag a := ⟨a,rfl⟩
theorem diag_full_ran (b : Bool) : Ran diag b := ⟨b,rfl⟩
theorem anti_full_dom (a : Bool) : Dom anti a := by
  cases a
  · exact ⟨true,fun h => Bool.noConfusion h⟩
  · exact ⟨false,fun h => Bool.noConfusion h⟩
theorem anti_full_ran (b : Bool) : Ran anti b := by
  cases b
  · exact ⟨true,fun h => Bool.noConfusion h⟩
  · exact ⟨false,fun h => Bool.noConfusion h⟩
theorem diag_anti_disjoint (a b : Bool) : ¬ (diag a b ∧ anti a b) := fun h => h.2 h.1
theorem diag_anti_distinct : diag ≠ anti := by
  intro h
  have e := congrFun (congrFun h false) false
  have x : anti false false := Eq.mp e rfl
  exact x rfl
theorem same_dom_ran_distinct_relations : Dom diag = Dom anti ∧ Ran diag = Ran anti ∧ diag ≠ anti := by
  refine ⟨?_,?_,diag_anti_distinct⟩
  · funext a
    exact propext ⟨fun _ => anti_full_dom a,fun _ => diag_full_dom a⟩
  · funext b
    exact propext ⟨fun _ => anti_full_ran b,fun _ => diag_full_ran b⟩
theorem no_projection_decoder :
    ¬ ∃ d : (Bool → Prop) → (Bool → Prop) → Bool → Bool → Prop,
      ∀ R : Bool → Bool → Prop, d (Dom R) (Ran R) = R := by
  rintro ⟨d,h⟩
  obtain ⟨a,b,ne⟩ := same_dom_ran_distinct_relations
  apply ne
  calc
    diag = d (Dom diag) (Ran diag) := (h diag).symm
    _ = d (Dom anti) (Ran anti) := by rw [a,b]
    _ = anti := h anti
theorem full_cut_dom (a : Bool) : Dom (Cut allEdges false false) a := by
  exact ⟨true,True.intro,fun h => Bool.noConfusion h.2⟩
theorem full_cut_ran (b : Bool) : Ran (Cut allEdges false false) b := by
  exact ⟨true,True.intro,fun h => Bool.noConfusion h.1⟩
theorem edge_lost_both_projections_same :
    ¬ Cut allEdges false false false false ∧
      Dom (Cut allEdges false false) = Dom allEdges ∧
      Ran (Cut allEdges false false) = Ran allEdges := by
  refine ⟨cut_removed _ _ _,?_,?_⟩
  · funext a
    exact propext ⟨fun _ => ⟨true,True.intro⟩,fun _ => full_cut_dom a⟩
  · funext b
    exact propext ⟨fun _ => ⟨true,True.intro⟩,fun _ => full_cut_ran b⟩
theorem cut_row_not_same_as_cut_edge :
    Cut allEdges false false false true ∧ ¬ CutRow allEdges false false true :=
  ⟨⟨True.intro,fun h => Bool.noConfusion h.2⟩,cut_row_removed _ _ _⟩
theorem cut_column_not_same_as_cut_edge :
    Cut allEdges false false true false ∧ ¬ CutColumn allEdges false true false :=
  ⟨⟨True.intro,fun h => Bool.noConfusion h.1⟩,cut_column_removed _ _ _⟩
theorem cut_edge_not_symmetric_operation :
    Cut allEdges false true true false ∧ ¬ Cut allEdges true false true false :=
  ⟨⟨True.intro,fun h => Bool.noConfusion h.1⟩,cut_removed _ _ _⟩

structure Judgment where
  observed : Bool
  accepted : Bool
  attachedFlag : Bool
  permission : Bool
  deriving DecidableEq
def release (j : Judgment) : Judgment := {j with attachedFlag := false}
def retract (j : Judgment) : Judgment := {j with accepted := false}
def justified (j : Judgment) : Bool := j.observed && j.accepted
def mayAct (j : Judgment) : Bool := justified j && j.permission
def attachedJudgment : Judgment := ⟨true,true,true,false⟩
def unsupported : Judgment := ⟨false,true,true,false⟩
theorem release_keeps_record (j : Judgment) : (release j).observed = j.observed := rfl
theorem release_keeps_acceptance (j : Judgment) : (release j).accepted = j.accepted := rfl
theorem release_removes_flag (j : Judgment) : (release j).attachedFlag = false := rfl
theorem release_keeps_permission (j : Judgment) : (release j).permission = j.permission := rfl
theorem release_keeps_justification (j : Judgment) : justified (release j) = justified j := rfl
theorem release_keeps_execution (j : Judgment) : mayAct (release j) = mayAct j := rfl
theorem release_is_idempotent (j : Judgment) : release (release j) = release j := rfl
theorem retract_keeps_evidence (j : Judgment) : (retract j).observed = j.observed := rfl
theorem retract_removes_acceptance (j : Judgment) : (retract j).accepted = false := rfl
theorem retract_disables_execution (j : Judgment) : mayAct (retract j) = false := by
  simp [mayAct,justified,retract]
theorem release_not_retraction : release attachedJudgment ≠ retract attachedJudgment := by decide
theorem release_without_justification : justified (release unsupported) = false := rfl
theorem justified_without_permission :
    justified (release attachedJudgment) = true ∧ mayAct (release attachedJudgment) = false :=
  ⟨rfl,rfl⟩
theorem may_act_requires_permission (j : Judgment) (h : mayAct j = true) : j.permission = true := by
  simp [mayAct] at h
  exact h.2
theorem acceptance_not_justification : unsupported.accepted = true ∧ justified unsupported = false :=
  ⟨rfl,rfl⟩
theorem permission_not_justification :
    (⟨false,false,false,true⟩ : Judgment).permission = true ∧
      mayAct (⟨false,false,false,true⟩ : Judgment) = false := ⟨rfl,rfl⟩

def Supported (r s : Bool) : Bool := r || s
theorem remaining_independent_support (r : Bool) : Supported r true = true ∧ Supported false true = true := by
  cases r <;> decide
theorem only_support_removed : Supported true false = true ∧ Supported false false = false := by decide
theorem same_adopted_result_different_supports :
    Supported true false = Supported false true ∧ (true,false) ≠ (false,true) := by decide
theorem no_support_decoder :
    ¬ ∃ d : Bool → Bool × Bool, ∀ r s, d (Supported r s) = (r,s) := by
  rintro ⟨d,h⟩
  exact same_adopted_result_different_supports.2 ((h true false).symm.trans (h false true))
theorem missing_not_observed_nonrelation : (none : Option Bool) ≠ some false := by decide

def CutBy {A B : Type} (R C : A → B → Prop) (a : A) (b : B) : Prop := R a b ∧ ¬ C a b
def Pull {A B X Y : Type} (f : X → A) (g : Y → B) (R : A → B → Prop) (x : X) (y : Y) : Prop :=
  R (f x) (g y)
def Push {A B X Y : Type} (f : A → X) (g : B → Y) (R : A → B → Prop) (x : X) (y : Y) : Prop :=
  ∃ a b, f a = x ∧ g b = y ∧ R a b
theorem pull_cut_commutes {A B X Y : Type} (f : X → A) (g : Y → B) (R C : A → B → Prop)
    (x : X) (y : Y) : Pull f g (CutBy R C) x y ↔ CutBy (Pull f g R) (Pull f g C) x y := Iff.rfl
theorem cut_after_push_implies_push_cut {A B X Y : Type} (f : A → X) (g : B → Y)
    (R C : A → B → Prop) (x : X) (y : Y) :
    CutBy (Push f g R) (Push f g C) x y → Push f g (CutBy R C) x y := by
  rintro ⟨⟨a,b,fa,gb,r⟩,nc⟩
  exact ⟨a,b,fa,gb,r,fun c => nc ⟨a,b,fa,gb,c⟩⟩
theorem push_cut_commutes_if_fiber_invariant {A B X Y : Type} (f : A → X) (g : B → Y)
    (R C : A → B → Prop)
    (inv : ∀ a a' b b', f a = f a' → g b = g b' → (C a b ↔ C a' b'))
    (x : X) (y : Y) :
    Push f g (CutBy R C) x y ↔ CutBy (Push f g R) (Push f g C) x y := by
  constructor
  · rintro ⟨a,b,fa,gb,r,nc⟩
    refine ⟨⟨a,b,fa,gb,r⟩,?_⟩
    rintro ⟨a',b',fa',gb',c⟩
    exact nc ((inv a a' b b' (fa.trans fa'.symm) (gb.trans gb'.symm)).mpr c)
  · exact cut_after_push_implies_push_cut f g R C x y
def collapse (_ : Bool) : Unit := ()
theorem push_cut_counterexample :
    Push collapse collapse (CutBy allEdges diag) () () ∧
      ¬ CutBy (Push collapse collapse allEdges) (Push collapse collapse diag) () () := by
  refine ⟨⟨false,true,rfl,rfl,True.intro,?_⟩,?_⟩
  · intro h
    cases h
  · intro h
    exact h.2 ⟨false,false,rfl,rfl,rfl⟩
theorem cut_not_injective :
    Cut allEdges false false = Cut (Cut allEdges false false) false false ∧
      allEdges ≠ Cut allEdges false false := by
  refine ⟨?_,?_⟩
  · funext a b
    exact propext (cut_idempotent allEdges false a false b).symm
  · intro h
    have e := congrFun (congrFun h false) false
    exact cut_removed allEdges false false (Eq.mp e True.intro)
def Recognized {A B : Type} (p : A → Prop) (q : B → Prop) (R : A → B → Prop)
    (judged : A → B → Prop) (a : A) (b : B) := Effective p q R a b ∧ judged a b
theorem judgment_withdrawal_not_relation_loss :
    Effective (fun _ => True) (fun _ => True) diag false false ∧
      ¬ Recognized (fun _ => True) (fun _ => True) diag noEdges false false :=
  ⟨⟨True.intro,True.intro,rfl⟩,fun h => h.2⟩
theorem conjunctive_support_loss :
    (true && true) = true ∧ (false && true) = false := by decide
def sharedSupport (source : Bool) (r s : Bool) : Bool := source && Supported r s
theorem common_source_loss (r s : Bool) : sharedSupport false r s = false := rfl
end Madhyamaka.Ch27V27

#print axioms Madhyamaka.Ch27V27.effective_requires_relation
#print axioms Madhyamaka.Ch27V27.effective_requires_subject
#print axioms Madhyamaka.Ch27V27.effective_requires_object
#print axioms Madhyamaka.Ch27V27.unavailable_object_masks_relation
#print axioms Madhyamaka.Ch27V27.endpoints_not_relation
#print axioms Madhyamaka.Ch27V27.stored_relation_not_effective
#print axioms Madhyamaka.Ch27V27.cut_subset
#print axioms Madhyamaka.Ch27V27.cut_removed
#print axioms Madhyamaka.Ch27V27.cut_other
#print axioms Madhyamaka.Ch27V27.cut_other_subject
#print axioms Madhyamaka.Ch27V27.cut_other_object
#print axioms Madhyamaka.Ch27V27.cut_idempotent
#print axioms Madhyamaka.Ch27V27.cuts_commute
#print axioms Madhyamaka.Ch27V27.cut_row_removed
#print axioms Madhyamaka.Ch27V27.cut_column_removed
#print axioms Madhyamaka.Ch27V27.cut_row_other
#print axioms Madhyamaka.Ch27V27.cut_column_other
#print axioms Madhyamaka.Ch27V27.cut_row_implies_cut_edge
#print axioms Madhyamaka.Ch27V27.cut_col_implies_cut_edge
#print axioms Madhyamaka.Ch27V27.cut_relation_not_delete_endpoints
#print axioms Madhyamaka.Ch27V27.dom_monotone
#print axioms Madhyamaka.Ch27V27.ran_monotone
#print axioms Madhyamaka.Ch27V27.cut_dom_can_survive
#print axioms Madhyamaka.Ch27V27.cut_ran_can_survive
#print axioms Madhyamaka.Ch27V27.diag_full_dom
#print axioms Madhyamaka.Ch27V27.diag_full_ran
#print axioms Madhyamaka.Ch27V27.anti_full_dom
#print axioms Madhyamaka.Ch27V27.anti_full_ran
#print axioms Madhyamaka.Ch27V27.diag_anti_disjoint
#print axioms Madhyamaka.Ch27V27.diag_anti_distinct
#print axioms Madhyamaka.Ch27V27.same_dom_ran_distinct_relations
#print axioms Madhyamaka.Ch27V27.no_projection_decoder
#print axioms Madhyamaka.Ch27V27.full_cut_dom
#print axioms Madhyamaka.Ch27V27.full_cut_ran
#print axioms Madhyamaka.Ch27V27.edge_lost_both_projections_same
#print axioms Madhyamaka.Ch27V27.cut_row_not_same_as_cut_edge
#print axioms Madhyamaka.Ch27V27.cut_column_not_same_as_cut_edge
#print axioms Madhyamaka.Ch27V27.cut_edge_not_symmetric_operation
#print axioms Madhyamaka.Ch27V27.release_keeps_record
#print axioms Madhyamaka.Ch27V27.release_keeps_acceptance
#print axioms Madhyamaka.Ch27V27.release_removes_flag
#print axioms Madhyamaka.Ch27V27.release_keeps_permission
#print axioms Madhyamaka.Ch27V27.release_keeps_justification
#print axioms Madhyamaka.Ch27V27.release_keeps_execution
#print axioms Madhyamaka.Ch27V27.release_is_idempotent
#print axioms Madhyamaka.Ch27V27.retract_keeps_evidence
#print axioms Madhyamaka.Ch27V27.retract_removes_acceptance
#print axioms Madhyamaka.Ch27V27.retract_disables_execution
#print axioms Madhyamaka.Ch27V27.release_not_retraction
#print axioms Madhyamaka.Ch27V27.release_without_justification
#print axioms Madhyamaka.Ch27V27.justified_without_permission
#print axioms Madhyamaka.Ch27V27.may_act_requires_permission
#print axioms Madhyamaka.Ch27V27.acceptance_not_justification
#print axioms Madhyamaka.Ch27V27.permission_not_justification
#print axioms Madhyamaka.Ch27V27.remaining_independent_support
#print axioms Madhyamaka.Ch27V27.only_support_removed
#print axioms Madhyamaka.Ch27V27.same_adopted_result_different_supports
#print axioms Madhyamaka.Ch27V27.no_support_decoder
#print axioms Madhyamaka.Ch27V27.missing_not_observed_nonrelation
#print axioms Madhyamaka.Ch27V27.pull_cut_commutes
#print axioms Madhyamaka.Ch27V27.cut_after_push_implies_push_cut
#print axioms Madhyamaka.Ch27V27.push_cut_commutes_if_fiber_invariant
#print axioms Madhyamaka.Ch27V27.push_cut_counterexample
#print axioms Madhyamaka.Ch27V27.cut_not_injective
#print axioms Madhyamaka.Ch27V27.judgment_withdrawal_not_relation_loss
#print axioms Madhyamaka.Ch27V27.conjunctive_support_loss
#print axioms Madhyamaka.Ch27V27.common_source_loss
