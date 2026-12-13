/- Synthetic lifecycle for MMK 10.9, not a proof of the verse. -/
namespace Ch10V09FirstEstablishment

abbrev State := Nat × Bool

inductive Act where
  | establish
  | recheck
  | close

inductive Step : Act → State → State → Prop where
  | establish (n : Nat) : Step .establish (n, false) (n, true)
  | recheck (n : Nat) : Step .recheck (n, true) (n, true)
  | close (n : Nat) : Step .close (n, true) (n + 1, false)

theorem cannot_establish_from_active (n : Nat) {s : State} :
    ¬ Step .establish (n, true) s := by
  intro h
  cases h

theorem can_recheck_active (n : Nat) : Step .recheck (n, true) (n, true) :=
  .recheck n

theorem recheck_does_not_change_state {s t : State} (h : Step .recheck s t) :
    s = t := by
  cases h
  rfl

theorem another_epoch_allows_establishment (n : Nat) :
    Step .close (n, true) (n + 1, false) ∧
      Step .establish (n + 1, false) (n + 1, true) :=
  ⟨.close n, .establish (n + 1)⟩

theorem renewed_active_state_has_different_epoch (n : Nat) :
    ((n, true) : State) ≠ (n + 1, true) := by
  intro h
  exact (Nat.ne_of_lt (Nat.lt_succ_self n)) (congrArg Prod.fst h)

-- Explicit premises of a toy eligibility rule, not conditions on all causes.
def WaitingAllowed (subjectReady objectReady : Bool) : Prop :=
  subjectReady = true ∧ objectReady = true

theorem ready_subject_without_object_is_not_enough :
    ¬ WaitingAllowed true false := by
  intro h
  cases h.2

theorem ready_object_without_subject_is_not_enough :
    ¬ WaitingAllowed false true := by
  intro h
  cases h.1

-- A separate clock model: readiness at an instant does not imply absence.
def ReadyAt (startTime t : Nat) : Prop := startTime ≤ t

theorem ready_object_can_coexist_with_subject :
    ReadyAt 0 0 ∧ ReadyAt 0 0 :=
  ⟨Nat.le_refl 0, Nat.le_refl 0⟩

theorem earlier_object_has_no_subject_yet {objStart subStart : Nat}
    (earlier : objStart < subStart) :
    ReadyAt objStart objStart ∧ ¬ ReadyAt subStart objStart :=
  ⟨Nat.le_refl objStart, Nat.not_le_of_lt earlier⟩

#print axioms ready_object_can_coexist_with_subject
#print axioms earlier_object_has_no_subject_yet
#print axioms cannot_establish_from_active
#print axioms can_recheck_active
#print axioms recheck_does_not_change_state
#print axioms another_epoch_allows_establishment
#print axioms renewed_active_state_has_different_epoch
#print axioms ready_subject_without_object_is_not_enough
#print axioms ready_object_without_subject_is_not_enough

end Ch10V09FirstEstablishment
