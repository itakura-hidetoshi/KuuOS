import Lean

namespace Madhyamaka.Ch07V22

/-- Synthetic episode key: object, version, instant, and frame. -/
structure Scope where
  object : Nat
  version : Nat
  instant : Nat
  frame : Nat

theorem same_scope_excludes {Begins Ends : Scope → Prop}
    (exclusive : ∀ s, Ends s → Begins s → False) (s : Scope) (h : Ends s) :
    ¬ Begins s := exclusive s h

def exampleScope (v : Nat) : Scope := ⟨1, v, 3, 2⟩
def begins (s : Scope) : Prop := s.version = 1
def ends (s : Scope) : Prop := s.version = 0

theorem scoped_exclusive (s : Scope) : ends s → begins s → False := by
  intro he hb
  exact Nat.noConfusion (he.symm.trans hb)

theorem same_instant_distinct_versions :
    (exampleScope 0).instant = (exampleScope 1).instant ∧
      ends (exampleScope 0) ∧ begins (exampleScope 1) :=
  ⟨rfl, rfl, rfl⟩

theorem not_ending_not_beginning :
    ¬ ends (exampleScope 2) ∧ ¬ begins (exampleScope 2) := by
  constructor
  · intro h
    cases h
  · intro h
    cases h

def endsAt (t : Nat) : Prop := t = 1

theorem local_non_end_not_permanence : ¬ endsAt 0 ∧ ¬ (∀ t, ¬ endsAt t) := by
  constructor
  · intro h
    cases h
  · intro h
    exact h 1 rfl

/-- Lack of a report is not a proof of no ending. -/
def endingReported (_ : Scope) : Prop := False

theorem no_report_can_coexist_with_ending :
    ¬ endingReported (exampleScope 0) ∧ ends (exampleScope 0) :=
  ⟨fun h => h, rfl⟩

/-- Synthetic continuity rule; neither title equality nor an immutable snapshot. -/
def consecutive (old new : Scope) : Prop :=
  old.object = new.object ∧ new.version = old.version + 1

theorem continuity_with_snapshot_change :
    consecutive (exampleScope 0) (exampleScope 1) ∧
      exampleScope 0 ≠ exampleScope 1 := by
  constructor
  · exact ⟨rfl, rfl⟩
  · intro h
    exact Nat.noConfusion (congrArg Scope.version h)

#print axioms continuity_with_snapshot_change
#print axioms same_scope_excludes
#print axioms scoped_exclusive
#print axioms same_instant_distinct_versions
#print axioms not_ending_not_beginning
#print axioms local_non_end_not_permanence
#print axioms no_report_can_coexist_with_ending

end Madhyamaka.Ch07V22
