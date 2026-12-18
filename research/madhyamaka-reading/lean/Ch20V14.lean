/- MMK 20.14: synthetic separation of temporal coverage and delayed effects. -/
namespace Madhyamaka.Ch20V14

inductive Phase where
  | past | now | future
  deriving DecidableEq

def RowAbsent (R : Phase → Phase → Prop) (c : Phase) : Prop := ∀ f, ¬ R c f

def ColumnAbsent (R : Phase → Phase → Prop) (f : Phase) : Prop := ∀ c, ¬ R c f

theorem all_rows_iff_all_columns (R : Phase → Phase → Prop) :
    (∀ c, RowAbsent R c) ↔ (∀ f, ColumnAbsent R f) :=
  ⟨fun h f c => h c f, fun h c f => h f c⟩

def offRow (c f : Phase) : Prop := c = .past ∧ f = .now

theorem one_row_not_same_column : RowAbsent offRow .now ∧ ¬ ColumnAbsent offRow .now := by
  constructor
  · intro f h
    cases h.1
  · intro h
    exact h .past ⟨rfl, rfl⟩

theorem matrix_coverage_does_not_prove_absence :
    offRow .past .now ∧ ¬ (∀ c, RowAbsent offRow c) := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro h
  exact h .past .now ⟨rfl, rfl⟩

def offColumn (c f : Phase) : Prop := c = .now ∧ f = .future

theorem one_column_not_same_row :
    ColumnAbsent offColumn .now ∧ ¬ RowAbsent offColumn .now := by
  constructor
  · intro c h
    cases h.2
  · intro h
    exact h .future ⟨rfl, rfl⟩

structure Life where
  birth : Nat
  endExclusive : Nat

def Present (x : Life) (t : Nat) : Prop := x.birth ≤ t ∧ t < x.endExclusive

def Lost (x : Life) (t : Nat) : Prop := x.endExclusive ≤ t

theorem earlier_birth_not_always_loss :
    ∃ x : Life, x.birth < 3 ∧ Present x 3 ∧ ¬ Lost x 3 := by
  refine ⟨⟨0, 5⟩, ?_⟩
  unfold Present Lost
  decide

def TriggerAt (t : Nat) : Prop := t = 0

def CarryAt (t : Nat) : Prop := 1 ≤ t ∧ t ≤ 2

def ResultAt (laterEnabled : Bool) (t : Nat) : Prop :=
  laterEnabled = true ∧ CarryAt 2 ∧ t = 2

theorem neither_run_has_present_result :
    ¬ ResultAt true 0 ∧ ¬ ResultAt false 0 := by
  unfold ResultAt CarryAt
  decide

theorem same_prefix_different_later_conditions :
    TriggerAt 0 ∧ CarryAt 1 ∧ ResultAt true 2 ∧ ¬ ResultAt false 2 := by
  unfold TriggerAt ResultAt CarryAt
  decide

theorem mediated_result_without_direct_overlap :
    TriggerAt 0 ∧ CarryAt 1 ∧ ResultAt true 2 ∧
      (∀ t, ¬ (TriggerAt t ∧ ResultAt true t)) := by
  refine ⟨rfl, by unfold CarryAt; decide, by unfold ResultAt CarryAt; decide, ?_⟩
  intro t h
  have ht : t = 0 := h.1
  have ht' : t = 2 := h.2.2.2
  exact Nat.noConfusion (ht.symm.trans ht')

def ChainResultAt (latched enabled : Bool) (t : Nat) : Prop :=
  latched = true ∧ ResultAt enabled t

theorem both_conditions_matter_in_chain :
    ChainResultAt true true 2 ∧ ¬ ChainResultAt false true 2 ∧
      ¬ ChainResultAt true false 2 := by
  unfold ChainResultAt ResultAt CarryAt
  decide

inductive Carrier where
  | written | other
  deriving DecidableEq

def WriteLink (x : Carrier) : Prop := x = .written

def ReadLink (x : Carrier) : Prop := x = .other

theorem two_segments_need_a_shared_carrier :
    (∃ x, WriteLink x) ∧ (∃ x, ReadLink x) ∧
      ¬ (∃ x, WriteLink x ∧ ReadLink x) := by
  refine ⟨⟨.written, rfl⟩, ⟨.other, rfl⟩, ?_⟩
  rintro ⟨x, h, k⟩
  have h' : x = Carrier.written := h
  have k' : x = Carrier.other := k
  exact Carrier.noConfusion (h'.symm.trans k')

#print axioms two_segments_need_a_shared_carrier
#print axioms matrix_coverage_does_not_prove_absence
#print axioms both_conditions_matter_in_chain
#print axioms all_rows_iff_all_columns
#print axioms one_row_not_same_column
#print axioms one_column_not_same_row
#print axioms earlier_birth_not_always_loss
#print axioms neither_run_has_present_result
#print axioms same_prefix_different_later_conditions
#print axioms mediated_result_without_direct_overlap

end Madhyamaka.Ch20V14
