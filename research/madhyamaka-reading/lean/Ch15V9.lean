namespace Ch15V9
structure Case where
  fixedNature : Bool
  before : Bool
  after : Bool

def StateDifference (c : Case) : Prop := c.before ≠ c.after

theorem no_change_under_two_bridges (c : Case)
    (present : c.fixedNature = true → ¬ StateDifference c)
    (absent : c.fixedNature = false → ¬ StateDifference c) :
    ¬ StateDifference c := by
  cases h : c.fixedNature with
  | false => exact absent h
  | true => exact present h

theorem change_with_no_fixed_flag :
    ∃ c : Case, c.fixedNature = false ∧ StateDifference c := by
  exact ⟨⟨false, false, true⟩, rfl, Bool.noConfusion⟩

theorem obstruction_needs_bridge (appearance intrinsic : Prop)
    (h : ¬ intrinsic) (bridge : appearance → intrinsic) : ¬ appearance :=
  fun a => h (bridge a)
theorem no_change_under_two_bridges_prop (Nature Change : Prop)
    (present : Nature → ¬ Change) (absent : ¬ Nature → ¬ Change) : ¬ Change :=
  fun ch => absent (fun nat => present nat ch) ch

def MatchedChange (correspondence comparable : Prop) (before after : Bool) : Prop :=
  correspondence ∧ comparable ∧ before ≠ after

theorem matched_requires_both {corr comp : Prop} {b a : Bool}
    (h : MatchedChange corr comp b a) : corr ∧ comp :=
  ⟨h.1, h.2.1⟩

theorem difference_without_match :
    StateDifference ⟨false, false, true⟩ ∧ ¬ MatchedChange False True false true :=
  ⟨Bool.noConfusion, fun m => m.1⟩
end Ch15V9

#print axioms Ch15V9.no_change_under_two_bridges
#print axioms Ch15V9.change_with_no_fixed_flag
#print axioms Ch15V9.obstruction_needs_bridge
#print axioms Ch15V9.no_change_under_two_bridges_prop
#print axioms Ch15V9.matched_requires_both
#print axioms Ch15V9.difference_without_match
