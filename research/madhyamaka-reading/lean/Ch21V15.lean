namespace Madhyamaka.Ch21V15

structure Stage where
  serial : Nat
  display : Nat

def a : Stage := ⟨0, 7⟩
def b : Stage := ⟨1, 7⟩
def c : Stage := ⟨2, 7⟩
def otherB : Stage := ⟨1, 8⟩
def d : Stage := ⟨3, 7⟩

inductive Step : Stage → Stage → Prop where
  | first : Step a b
  | second : Step b c

inductive Lineage : Stage → Stage → Prop where
  | one {x y} : Step x y → Lineage x y
  | more {x y z} : Step x y → Lineage y z → Lineage x z

theorem chain_without_same_stage : Lineage a c ∧ a ≠ c := by
  refine ⟨.more .first (.one .second), ?_⟩
  intro h
  have k := congrArg Stage.serial h
  change 0 = 2 at k
  cases k

theorem every_step_forward {x y} (h : Step x y) : x.serial < y.serial := by
  cases h <;> decide

theorem lineage_forward {x y} (h : Lineage x y) : x.serial < y.serial := by
  induction h with
  | one h => exact every_step_forward h
  | more h _ ih => exact Nat.lt_trans (every_step_forward h) ih

theorem same_time_not_same_boundary : b.serial = otherB.serial ∧ b ≠ otherB := by
  refine ⟨rfl, ?_⟩
  intro h
  have k := congrArg Stage.display h
  change 7 = 8 at k
  cases k

theorem stage_d_has_no_incoming (x : Stage) : ¬ Step x d := by
  intro h
  nomatch h

theorem lineage_ends_before_d {x y : Stage} (h : Lineage x y) : y ≠ d := by
  induction h with
  | one e =>
      intro ey
      cases ey
      exact stage_d_has_no_incoming _ e
  | more _ _ ih => exact ih

theorem stage_d_has_no_lineage (x : Stage) : ¬ Lineage x d := by
  intro h
  exact lineage_ends_before_d h rfl

theorem same_display_later_not_lineage :
    a.display = d.display ∧ a.serial < d.serial ∧ ¬ Lineage a d :=
  ⟨rfl, by decide, stage_d_has_no_lineage a⟩


inductive Alternate : Stage → Stage → Prop where
  | second : Alternate otherB c

def shown (_ : Stage) : Nat := 7

inductive Bridge : Stage → Stage → Prop where
  | recorded : Bridge b otherB

def Joined (R : Stage → Stage → Prop) : Prop :=
  ∃ x y, Step a x ∧ R x y ∧ Alternate y c

theorem different_junction_same_display : shown b = shown otherB ∧ b ≠ otherB :=
  ⟨rfl, same_time_not_same_boundary.2⟩

theorem mismatched_edges_do_not_join : ¬ Joined Eq := by
  rintro ⟨x, y, f, h, g⟩
  cases f
  cases g
  exact same_time_not_same_boundary.2 h

theorem witnessed_bridge_joins : Joined Bridge :=
  ⟨b, otherB, .first, .recorded, .second⟩

theorem path_not_direct_step : Lineage a c ∧ ¬ Step a c := by
  refine ⟨chain_without_same_stage.1, ?_⟩
  intro h
  nomatch h

#print axioms different_junction_same_display
#print axioms mismatched_edges_do_not_join
#print axioms witnessed_bridge_joins
#print axioms path_not_direct_step
#print axioms chain_without_same_stage
#print axioms every_step_forward
#print axioms lineage_forward
#print axioms same_time_not_same_boundary
#print axioms stage_d_has_no_incoming
#print axioms lineage_ends_before_d
#print axioms stage_d_has_no_lineage
#print axioms same_display_later_not_lineage

end Madhyamaka.Ch21V15
