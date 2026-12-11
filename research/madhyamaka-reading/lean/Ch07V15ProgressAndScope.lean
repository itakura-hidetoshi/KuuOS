/- A synthetic scope and observation model, not a proof of MMK 7.14. -/
namespace Ch07V15

inductive Phase where
  | pending | ongoing | completed

def AdmittedAt (phase : Phase) (prerequisite : Bool) : Prop :=
  phase = .pending ∧ prerequisite = true

theorem pending_does_not_fix_eligibility :
    AdmittedAt .pending true ∧ ¬ AdmittedAt .pending false := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro h
  cases h.2

structure Record where
  event : Nat
  slot : Nat
  before : Phase
  after : Phase

def InProgress (r : Record) : Prop :=
  r.before = .pending ∧ r.after = .ongoing

def Completed (r : Record) : Prop := r.after = .completed

def phaseLabel (r : Record) : Phase := r.after

def slotFromPhase (slot : Nat) : Phase → Option Nat
  | .pending => none
  | .ongoing => some slot
  | .completed => none

def progressSlot (r : Record) : Option Nat := slotFromPhase r.slot r.after

theorem label_of_progress {r} (h : InProgress r) : phaseLabel r = .ongoing := h.2

theorem progress_not_completion {r} (h : InProgress r) : ¬ Completed r := by
  intro c
  have bad : Phase.ongoing = Phase.completed := h.2.symm.trans c
  cases bad

theorem reported_slot_follows_record {r} (h : InProgress r) :
    progressSlot r = some r.slot := by
  exact congrArg (slotFromPhase r.slot) h.2

def p : Record := ⟨10, 2, .pending, .ongoing⟩
def q : Record := ⟨11, 2, .pending, .ongoing⟩
def r : Record := ⟨10, 2, .pending, .pending⟩

theorem a_slot_is_not_a_phase : p.slot = r.slot ∧ progressSlot p ≠ progressSlot r := by
  constructor
  · rfl
  · intro bad
    change some (2 : Nat) = none at bad
    cases bad

theorem the_same_progress_slot_can_name_distinct_events :
    progressSlot p = progressSlot q ∧ p.event ≠ q.event := by
  constructor
  · rfl
  · intro h
    change (10 : Nat) = 11 at h
    cases h

def CanTransfer (source target : Record) : Prop :=
  source.event = target.event ∧ source.slot = target.slot

theorem matching_slot_alone_cannot_transfer : ¬ CanTransfer p q := by
  intro h
  exact the_same_progress_slot_can_name_distinct_events.2 h.1

theorem progress_compatible_with_later_completion :
    ∃ s : Record, InProgress p ∧ p.event = s.event ∧ p.after = s.before ∧ Completed s :=
  ⟨⟨10, 3, .ongoing, .completed⟩, ⟨rfl, rfl⟩, rfl, rfl, rfl⟩

#print axioms pending_does_not_fix_eligibility
#print axioms label_of_progress
#print axioms progress_not_completion
#print axioms reported_slot_follows_record
#print axioms a_slot_is_not_a_phase
#print axioms the_same_progress_slot_can_name_distinct_events
#print axioms matching_slot_alone_cannot_transfer
#print axioms progress_compatible_with_later_completion
end Ch07V15
